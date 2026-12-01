import Foundation
import Vapor

struct RechercheAlimentQueryDTO: Content {
    var recherche: String?
}

struct AlimentResponseDTO: Content {
    let id: UUID
    let nom: String
    let caloriesPour100g: Decimal
    let proteinesPour100g: Decimal
    let glucidesPour100g: Decimal
    let lipidesPour100g: Decimal
}