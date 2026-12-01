import Vapor
import Fluent

struct ClearAlimentsCommand: AsyncCommand {

    struct Signature: CommandSignature {
        @Flag(name: "confirm")
        var confirm: Bool
    }

    var help: String {
        "Supprime tous les aliments de la base."
    }

    func run(using context: CommandContext, signature: Signature) async throws {
        guard signature.confirm else {
            throw Abort(
                .badRequest,
                reason: "Relance avec --confirm pour vider la table des aliments."
            )
        }

        try await Aliment.query(on: context.application.db).delete()

        context.console.print("Tous les aliments ont été supprimés.")
    }
}