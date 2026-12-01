import Foundation
import Vapor

struct CreerRepasRequestDTO: Content {
    let type: TypeRepas
    let dateHeure: String
    let lignes: [CreerLigneRepasRequestDTO]
}

struct CreerLigneRepasRequestDTO: Content {
    let alimentId: UUID
    let quantiteGrammes: Decimal
}

struct RepasQueryDTO: Content {
    var date: String?
}

struct LigneRepasResponseDTO: Content {
    let aliment: AlimentResponseDTO
    let quantiteGrammes: Decimal
}

struct NutritionResponseDTO: Content {
    let calories: Decimal
    let proteines: Decimal
    let glucides: Decimal
    let lipides: Decimal
}

struct RepasResponseDTO: Content {
    let id: UUID
    let dateHeure: String
    let type: TypeRepas
    let lignes: [LigneRepasResponseDTO]
    let nutrition: NutritionResponseDTO
}