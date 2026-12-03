import Fluent
import Vapor

struct ClearDemoDataCommand: AsyncCommand {
    struct Signature: CommandSignature {
        @Flag(name: "confirm")
        var confirm: Bool
    }

    var help: String {
        "Supprime le compte de démonstration et ses données."
    }

    private let emailDemo = "demo@zakfit.local"

    func run(using context: CommandContext, signature: Signature) async throws {
        guard signature.confirm else {
            throw Abort(
                .badRequest,
                reason: "Relance avec --confirm pour supprimer les données du compte de démonstration."
            )
        }

        let resultats = try await context.application.db.transaction { database in
            guard let utilisateur = try await Utilisateur.query(on: database)
                .filter(\.$email == self.emailDemo)
                .first()
            else {
                return (repas: 0, lignes: 0, activites: 0, objectifs: 0)
            }

            let utilisateurID = try utilisateur.requireID()

            let repas = try await Repas.query(on: database)
                .filter(\.$utilisateur.$id == utilisateurID)
                .all()

            var lignesSupprimees = 0

            for repasItem in repas {
                let repasID = try repasItem.requireID()

                lignesSupprimees += try await LigneRepas.query(on: database)
                    .filter(\.$repas.$id == repasID)
                    .count()

                try await LigneRepas.query(on: database)
                    .filter(\.$repas.$id == repasID)
                    .delete()

                try await repasItem.delete(on: database)
            }

            let activites = try await Activite.query(on: database)
                .filter(\.$utilisateur.$id == utilisateurID)
                .all()

            for activite in activites {
                try await activite.delete(on: database)
            }

            let objectifs = try await Objectif.query(on: database)
                .filter(\.$utilisateur.$id == utilisateurID)
                .all()

            for objectif in objectifs {
                try await objectif.delete(on: database)
            }

            try await utilisateur.delete(on: database)

            return (
                repas: repas.count,
                lignes: lignesSupprimees,
                activites: activites.count,
                objectifs: objectifs.count
            )
        }

        context.console.print("Données du compte de démonstration supprimées.")
        context.console.print("Repas supprimés : \(resultats.repas)")
        context.console.print("Lignes de repas supprimées : \(resultats.lignes)")
        context.console.print("Activités supprimées : \(resultats.activites)")
        context.console.print("Objectifs supprimés : \(resultats.objectifs)")
        context.console.print("Les aliments du catalogue ont été conservés.")
    }
}