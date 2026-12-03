import Fluent
import Foundation
import Vapor

struct SeedDemoDataCommand: AsyncCommand {
    struct Signature: CommandSignature {}

    var help: String {
        "Crée un utilisateur et un jeu de données de démonstration sur sept jours."
    }

    private struct RepasSeed {
        let heure: Int
        let type: TypeRepas
        let lignes: [(nomAliment: String, quantite: Decimal)]
    }

    private struct ActiviteSeed {
        let joursAvant: Int
        let heure: Int
        let type: TypeActivite
        let dureeMinutes: Int
        let caloriesBrulees: Decimal?
    }

    private struct ObjectifSeed {
        let type: TypeObjectif
        let cible: Decimal
        let unite: UniteObjectif
    }

    private let emailDemo = "demo@zakfit.local"
    private let motDePasseDemo = "ZakfitDemo123!"

    func run(using context: CommandContext, signature: Signature) async throws {
        let application = context.application
        let database = application.db

        let nomsAliments = [
            "Riz blanc cuit",
            "Poulet cuit",
            "Pomme",
            "Œuf entier",
            "Lentilles cuites"
        ]

        var alimentIDs: [String: UUID] = [:]

        for nom in nomsAliments {
            guard let aliment = try await Aliment.query(on: database)
                .filter(\.$nom == nom)
                .first()
            else {
                throw Abort(
                    .badRequest,
                    reason: "Aliment manquant : \(nom). Lance d’abord `swift run ZakfitApi seed-aliments`."
                )
            }

            alimentIDs[nom] = try aliment.requireID()
        }

        let alimentsParNom = alimentIDs

        // L’API Application de Vapor donne accès au même hasher que les routes.
        let motDePasseHash = try await application.password.async.hash(motDePasseDemo)

        var calendrierEnConfiguration = Calendar(identifier: .iso8601)
        calendrierEnConfiguration.timeZone = TimeZone(secondsFromGMT: 0)!
        let calendrier = calendrierEnConfiguration

        let aujourdHui = calendrier.startOfDay(for: Date())

        let activites: [ActiviteSeed] = [
            .init(joursAvant: 0, heure: 18, type: .cardio, dureeMinutes: 35, caloriesBrulees: 280),
            .init(joursAvant: 1, heure: 19, type: .yoga, dureeMinutes: 45, caloriesBrulees: nil),
            .init(joursAvant: 2, heure: 17, type: .musculation, dureeMinutes: 50, caloriesBrulees: 320),
            .init(joursAvant: 3, heure: 12, type: .marche, dureeMinutes: 30, caloriesBrulees: 140),
            .init(joursAvant: 4, heure: 18, type: .cardio, dureeMinutes: 40, caloriesBrulees: 310),
            .init(joursAvant: 6, heure: 10, type: .musculation, dureeMinutes: 55, caloriesBrulees: 350),
            .init(joursAvant: 6, heure: 16, type: .marche, dureeMinutes: 25, caloriesBrulees: 110)
        ]

        let objectifs: [ObjectifSeed] = [
            .init(type: .caloriesQuotidiennes, cible: 2200, unite: .kcalJour),
            .init(type: .activitePhysique, cible: 150, unite: .minutesSemaine),
            .init(type: .activitePhysique, cible: 3, unite: .seancesSemaine),
            .init(type: .activitePhysique, cible: 1500, unite: .kcalSemaine)
        ]

        let resultats = try await database.transaction { transaction in
            var utilisateur = try await Utilisateur.query(on: transaction)
                .filter(\.$email == self.emailDemo)
                .first()

            if utilisateur == nil {
                let nouveau = Utilisateur()
                nouveau.nom = "Martin"
                nouveau.prenom = "Alex"
                nouveau.email = self.emailDemo
                nouveau.motDePasseHash = motDePasseHash
                nouveau.tailleCm = 172
                nouveau.poidsKg = 72.5
                try await nouveau.save(on: transaction)
                utilisateur = nouveau
            } else if let existant = utilisateur {
                // Complète uniquement les données facultatives manquantes.
                if existant.tailleCm == nil {
                    existant.tailleCm = 172
                }
                if existant.poidsKg == nil {
                    existant.poidsKg = 72.5
                }
                try await existant.save(on: transaction)
                utilisateur = existant
            }

            guard let utilisateur,
                  let utilisateurID = utilisateur.id else {
                throw Abort(.internalServerError, reason: "Impossible de créer l’utilisateur de démonstration.")
            }

            var objectifsAjoutes = 0

            for seed in objectifs {
                let existe = try await Objectif.query(on: transaction)
                    .filter(\.$utilisateur.$id == utilisateurID)
                    .filter(\.$type == seed.type)
                    .filter(\.$unite == seed.unite)
                    .filter(\.$valeurCible == seed.cible)
                    .first()

                guard existe == nil else { continue }

                let objectif = Objectif()
                objectif.$utilisateur.id = utilisateurID
                objectif.type = seed.type
                objectif.valeurCible = seed.cible
                objectif.unite = seed.unite

                try await objectif.save(on: transaction)
                objectifsAjoutes += 1
            }

            var repasAjoutes = 0
            var lignesAjoutees = 0

            for joursAvant in 0..<7 {
                guard let debutJour = calendrier.date(
                    byAdding: .day,
                    value: -joursAvant,
                    to: aujourdHui
                ) else {
                    continue
                }

                for repasSeed in repasPour(joursAvant: joursAvant) {
                    guard let dateHeure = calendrier.date(
                        bySettingHour: repasSeed.heure,
                        minute: 0,
                        second: 0,
                        of: debutJour
                    ) else {
                        continue
                    }

                    let existe = try await Repas.query(on: transaction)
                        .filter(\.$utilisateur.$id == utilisateurID)
                        .filter(\.$dateHeure == dateHeure)
                        .filter(\.$type == repasSeed.type)
                        .first()

                    guard existe == nil else { continue }

                    let repas = Repas()
                    repas.$utilisateur.id = utilisateurID
                    repas.dateHeure = dateHeure
                    repas.type = repasSeed.type

                    try await repas.save(on: transaction)
                    let repasID = try repas.requireID()

                    for ligneSeed in repasSeed.lignes {
                        guard let alimentID = alimentsParNom[ligneSeed.nomAliment] else {
                            throw Abort(.internalServerError, reason: "Identifiant d’aliment manquant.")
                        }

                        let ligne = LigneRepas()
                        ligne.$repas.id = repasID
                        ligne.$aliment.id = alimentID
                        ligne.quantiteGrammes = ligneSeed.quantite

                        try await ligne.save(on: transaction)
                        lignesAjoutees += 1
                    }

                    repasAjoutes += 1
                }
            }

            var activitesAjoutees = 0

            for seed in activites {
                guard let jour = calendrier.date(
                    byAdding: .day,
                    value: -seed.joursAvant,
                    to: aujourdHui
                ),
                let dateHeure = calendrier.date(
                    bySettingHour: seed.heure,
                    minute: 0,
                    second: 0,
                    of: jour
                ) else {
                    continue
                }

                let existe = try await Activite.query(on: transaction)
                    .filter(\.$utilisateur.$id == utilisateurID)
                    .filter(\.$dateHeure == dateHeure)
                    .filter(\.$type == seed.type)
                    .filter(\.$dureeMinutes == seed.dureeMinutes)
                    .first()

                guard existe == nil else { continue }

                let activite = Activite()
                activite.$utilisateur.id = utilisateurID
                activite.type = seed.type
                activite.dateHeure = dateHeure
                activite.dureeMinutes = seed.dureeMinutes
                activite.caloriesBrulees = seed.caloriesBrulees

                try await activite.save(on: transaction)
                activitesAjoutees += 1
            }

            return (objectifsAjoutes, repasAjoutes, lignesAjoutees, activitesAjoutees)
        }

        context.console.print("Données de démonstration prêtes.")
        context.console.print("Compte : \(emailDemo)")
        context.console.print("Mot de passe initial : \(motDePasseDemo)")
        context.console.print("Objectifs ajoutés : \(resultats.0)")
        context.console.print("Repas ajoutés : \(resultats.1)")
        context.console.print("Lignes de repas ajoutées : \(resultats.2)")
        context.console.print("Activités ajoutées : \(resultats.3)")
        context.console.print("Les dates sont enregistrées en UTC.")
    }

    private func repasPour(joursAvant: Int) -> [RepasSeed] {
        let petitDejeuner: RepasSeed

        if joursAvant.isMultiple(of: 2) {
            petitDejeuner = .init(
                heure: 8,
                type: .petitDejeuner,
                lignes: [
                    ("Œuf entier", 100),
                    ("Pomme", 120)
                ]
            )
        } else {
            petitDejeuner = .init(
                heure: 7,
                type: .petitDejeuner,
                lignes: [
                    ("Œuf entier", 80),
                    ("Pomme", 160)
                ]
            )
        }

        let dejeuner = RepasSeed(
            heure: 12,
            type: .dejeuner,
            lignes: [
                ("Riz blanc cuit", Decimal(130 + joursAvant * 5)),
                ("Poulet cuit", Decimal(110 + joursAvant * 5)),
                ("Lentilles cuites", 80)
            ]
        )

        let diner: RepasSeed

        if joursAvant.isMultiple(of: 2) {
            diner = .init(
                heure: 19,
                type: .diner,
                lignes: [
                    ("Lentilles cuites", Decimal(150 + joursAvant * 5)),
                    ("Riz blanc cuit", 100)
                ]
            )
        } else {
            diner = .init(
                heure: 20,
                type: .diner,
                lignes: [
                    ("Poulet cuit", 100),
                    ("Riz blanc cuit", Decimal(120 + joursAvant * 5))
                ]
            )
        }

        var repas = [petitDejeuner, dejeuner, diner]

        // Collations certains jours pour couvrir ce type de repas.
        if joursAvant.isMultiple(of: 2) {
            repas.append(
                .init(
                    heure: 16,
                    type: .collation,
                    lignes: [("Pomme", Decimal(100 + joursAvant * 10))]
                )
            )
        }

        return repas
    }
}