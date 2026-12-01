import Vapor
import Fluent

struct SeedAlimentsCommand: AsyncCommand {
    struct Signature: CommandSignature {}

    var help: String {
        "Ajoute des aliments de démonstration dans la base."
    }

    private struct AlimentSeed {
        let nom: String
        let calories: Decimal
        let proteines: Decimal
        let glucides: Decimal
        let lipides: Decimal
    }

    func run(using context: CommandContext, signature: Signature) async throws {
        let database = context.application.db

        let aliments: [AlimentSeed] = [
            .init(nom: "Riz blanc cuit", calories: 130, proteines: 2.7, glucides: 28.0, lipides: 0.3),
            .init(nom: "Poulet cuit", calories: 165, proteines: 31.0, glucides: 0.0, lipides: 3.6),
            .init(nom: "Pomme", calories: 52, proteines: 0.3, glucides: 13.8, lipides: 0.2),
            .init(nom: "Œuf entier", calories: 155, proteines: 13.0, glucides: 1.1, lipides: 11.0),
            .init(nom: "Lentilles cuites", calories: 116, proteines: 9.0, glucides: 20.0, lipides: 0.4)
        ]

        var ajoutes = 0

        for alimentSeed in aliments {
            let existe = try await Aliment.query(on: database)
                .filter(\.$nom == alimentSeed.nom)
                .first()

            guard existe == nil else {
                continue
            }

            let aliment = Aliment()
            aliment.nom = alimentSeed.nom
            aliment.caloriesPour100g = alimentSeed.calories
            aliment.proteinesPour100g = alimentSeed.proteines
            aliment.glucidesPour100g = alimentSeed.glucides
            aliment.lipidesPour100g = alimentSeed.lipides

            try await aliment.save(on: database)
            ajoutes += 1
        }

        context.console.print("\(ajoutes) aliment(s) ajouté(s).")
    }
}