import Fluent
import Foundation
import JWT
import Vapor
import SQLKit

import Fluent
import Foundation
import SQLKit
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

        guard let sql = req.db as? any SQLDatabase else {
            throw Abort(
                .internalServerError,
                reason: "La base de données ne prend pas en charge SQL."
            )
        }

        let nutritionRows = try await sql.raw("""
            SELECT
                COALESCE(SUM(a.calories_pour_100g * lr.quantite_grammes / 100), 0) AS calories,
                COALESCE(SUM(a.proteines_pour_100g * lr.quantite_grammes / 100), 0) AS proteines,
                COALESCE(SUM(a.glucides_pour_100g * lr.quantite_grammes / 100), 0) AS glucides,
                COALESCE(SUM(a.lipides_pour_100g * lr.quantite_grammes / 100), 0) AS lipides
            FROM repas r
            INNER JOIN ligne_repas lr ON lr.repas_id = r.id
            INNER JOIN aliment a ON a.id = lr.aliment_id
            WHERE r.utilisateur_id = \(bind: token.userId)
              AND r.date_heure >= \(bind: jour)
              AND r.date_heure < \(bind: lendemain)
            """)
            .all(decoding: NutritionSQLRow.self)

        let nutrition = nutritionRows.first ?? .zero

        let activiteRows = try await sql.raw("""
            SELECT
                COUNT(CASE
                    WHEN date_heure >= \(bind: jour)
                     AND date_heure < \(bind: lendemain)
                    THEN 1
                END) AS nombre_seances_jour,

                COALESCE(SUM(CASE
                    WHEN date_heure >= \(bind: jour)
                     AND date_heure < \(bind: lendemain)
                    THEN duree_minutes ELSE 0
                END), 0) AS duree_jour,

                COALESCE(SUM(CASE
                    WHEN date_heure >= \(bind: jour)
                     AND date_heure < \(bind: lendemain)
                    THEN calories_brulees ELSE 0
                END), 0) AS calories_brulees_jour,

                COUNT(*) AS nombre_seances_semaine,
                COALESCE(SUM(duree_minutes), 0) AS duree_semaine,
                COALESCE(SUM(calories_brulees), 0) AS calories_brulees_semaine
            FROM activite
            WHERE utilisateur_id = \(bind: token.userId)
              AND date_heure >= \(bind: semaine.start)
              AND date_heure < \(bind: semaine.end)
            """)
            .all(decoding: ActiviteSQLRow.self)

        let activite = activiteRows.first ?? .zero

        let objectifs = try await Objectif.query(on: req.db)
            .filter(\.$utilisateur.$id == token.userId)
            .all()

        let avancements = try objectifs.map { objectif -> AvancementObjectifDTO in
            let valeurActuelle: Decimal

            switch objectif.unite {
            case .kcalJour:
                valeurActuelle = nutrition.calories

            case .minutesSemaine:
                valeurActuelle = Decimal(activite.dureeSemaine)

            case .seancesSemaine:
                valeurActuelle = Decimal(activite.nombreSeancesSemaine)

            case .kcalSemaine:
                valeurActuelle = activite.caloriesBruleesSemaine
            }

            let pourcentage: Double
            if objectif.valeurCible > .zero {
                pourcentage = min(
                    100,
                    max(
                        0,
                        NSDecimalNumber(
                            decimal: valeurActuelle / objectif.valeurCible * 100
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
                atteint: objectif.valeurCible > .zero
                    && valeurActuelle >= objectif.valeurCible
            )
        }

        return TableauDeBordResponseDTO(
            date: dateString,
            nutrition: NutritionJournaliereDTO(
                calories: nutrition.calories,
                proteines: nutrition.proteines,
                glucides: nutrition.glucides,
                lipides: nutrition.lipides
            ),
            activite: ResumeActiviteDTO(
                nombreSeances: activite.nombreSeancesJour,
                dureeTotaleMinutes: activite.dureeJour,
                caloriesBrulees: activite.caloriesBruleesJour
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

private struct NutritionSQLRow: Decodable, Sendable {
    let calories: Decimal
    let proteines: Decimal
    let glucides: Decimal
    let lipides: Decimal

    static let zero = NutritionSQLRow(
        calories: 0,
        proteines: 0,
        glucides: 0,
        lipides: 0
    )
}

private struct ActiviteSQLRow: Decodable, Sendable {
    let nombreSeancesJour: Int
    let dureeJour: Int
    let caloriesBruleesJour: Decimal
    let nombreSeancesSemaine: Int
    let dureeSemaine: Int
    let caloriesBruleesSemaine: Decimal

    enum CodingKeys: String, CodingKey {
        case nombreSeancesJour = "nombre_seances_jour"
        case dureeJour = "duree_jour"
        case caloriesBruleesJour = "calories_brulees_jour"
        case nombreSeancesSemaine = "nombre_seances_semaine"
        case dureeSemaine = "duree_semaine"
        case caloriesBruleesSemaine = "calories_brulees_semaine"
    }

    static let zero = ActiviteSQLRow(
        nombreSeancesJour: 0,
        dureeJour: 0,
        caloriesBruleesJour: 0,
        nombreSeancesSemaine: 0,
        dureeSemaine: 0,
        caloriesBruleesSemaine: 0
    )
}