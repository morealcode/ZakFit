import Vapor

struct ActiviteRequestDTO: Content {
    let type: TypeActivite
    let dateHeure: String
    let dureeMinutes: Int
    let caloriesBrulees: Decimal?
}

struct ActiviteQueryDTO: Content {
    let date: String?
}

struct ActiviteResponseDTO: Content {
    let id: UUID
    let type: TypeActivite
    let dateHeure: String
    let dureeMinutes: Int
    let caloriesBrulees: Decimal?
}