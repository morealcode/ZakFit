import Fluent
import Foundation
import JWT
import Vapor

struct TableauDeBordController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let protected = routes.grouped(
            SessionTokenDTO.authenticator(),
            SessionTokenDTO.guardMiddleware()
        )

        protected.get("api", "tableau-de-bord", use: show)
    }

    private func show(req: Request) async throws -> TableauDeBordResponseDTO {
        let token = try req.auth.require(SessionTokenDTO.self)
        let query = try req.query.decode(TableauDeBordQueryDTO.self)

        guard let dateString = query.date,
              let jour = parseDay(dateString),
              let lendemain = Calendar(identifier: .iso8601)
                .date(byAdding: .day, value: 1, to: jour),
              let semaine = Calendar(identifier: .iso8601)
                .dateInterval(of: .weekOfYear, for: jour) else {
            throw Abort(
                .badRequest,
                reason: "Le paramètre date doit respecter le format YYYY-MM-DD."
            )
        }

        // Repas de la journée, avec leurs lignes et les aliments associés.
        let repas = try await Repas.query(on: req.db)
            .filter(\.$utilisateur.$id == token.userId)
            .filter(\.$dateHeure >= jour)
            .filter(\.$dateHeure < lendemain)
            .with(\.$lignes) { lignes in
                lignes.with(\.$aliment)
            }
            .all()

        var calories = Decimal.zero
        var proteines = Decimal.zero
        var glucides = Decimal.zero
        var lipides = Decimal.zero

        for repasDuJour in repas {
            for ligne in repasDuJour.lignes {
                let proportion = ligne.quantiteGrammes / Decimal(100)
                calories += ligne.aliment.caloriesPour100g * proportion
                proteines += ligne.aliment.proteinesPour100g * proportion
                glucides += ligne.aliment.glucidesPour100g * proportion
                lipides += ligne.aliment.lipidesPour100g * proportion
            }
        }

        // Activités de la semaine : utilisées pour le résumé du jour
        // et pour calculer les objectifs hebdomadaires.
        let activitesSemaine = try await Activite.query(on: req.db)
            .filter(\.$utilisateur.$id == token.userId)
            .filter(\.$dateHeure >= semaine.start)
            .filter(\.$dateHeure < semaine.end)
            .all()

        let activitesJour = activitesSemaine.filter {
            $0.dateHeure >= jour && $0.dateHeure < lendemain
        }

        let dureeJour = activitesJour.reduce(0) {
            $0 + $1.dureeMinutes
        }

        let caloriesBruleesJour = activitesJour.reduce(Decimal.zero) {
            $0 + ($1.caloriesBrulees ?? Decimal.zero)
        }

        let objectifs = try await Objectif.query(on: req.db)
            .filter(\.$utilisateur.$id == token.userId)
            .all()

        let avancements = try objectifs.map { objectif -> AvancementObjectifDTO in
            let valeurActuelle: Decimal

            switch objectif.unite {
            case .kcalJour:
                valeurActuelle = calories

            case .minutesSemaine:
                valeurActuelle = activitesSemaine.reduce(Decimal.zero) {
                    $0 + Decimal($1.dureeMinutes)
                }

            case .seancesSemaine:
                valeurActuelle = Decimal(activitesSemaine.count)

            case .kcalSemaine:
                valeurActuelle = activitesSemaine.reduce(Decimal.zero) {
                    $0 + ($1.caloriesBrulees ?? Decimal.zero)
                }
            }

            let pourcentage: Double
            if objectif.valeurCible > Decimal.zero {
                pourcentage = min(
                    100,
                    max(
                        0,
                        NSDecimalNumber(
                            decimal: valeurActuelle / objectif.valeurCible * Decimal(100)
                        ).doubleValue
                    )
                )
            } else {
                pourcentage = 0
            }

            return AvancementObjectifDTO(
                id: try objectif.requireID(),
                type: objectif.type,
                unite: objectif.unite,
                valeurCible: objectif.valeurCible,
                valeurActuelle: valeurActuelle,
                pourcentage: pourcentage,
                atteint: objectif.valeurCible > Decimal.zero
                    && valeurActuelle >= objectif.valeurCible
            )
        }

        return TableauDeBordResponseDTO(
            date: dateString,
            nutrition: NutritionJournaliereDTO(
                calories: calories,
                proteines: proteines,
                glucides: glucides,
                lipides: lipides
            ),
            activite: ResumeActiviteDTO(
                nombreSeances: activitesJour.count,
                dureeTotaleMinutes: dureeJour,
                caloriesBrulees: caloriesBruleesJour
            ),
            objectifs: avancements
        )
    }

    private func parseDay(_ value: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.isLenient = false
        return formatter.date(from: value)
    }
}