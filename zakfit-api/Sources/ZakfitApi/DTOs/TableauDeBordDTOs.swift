import Vapor

struct TableauDeBordQueryDTO: Content {
    let date: String?
}

struct TableauDeBordResponseDTO: Content {
    let date: String
    let nutrition: NutritionJournaliereDTO
    let activite: ResumeActiviteDTO
    let objectifs: [AvancementObjectifDTO]
}

struct NutritionJournaliereDTO: Content {
    let calories: Decimal
    let proteines: Decimal
    let glucides: Decimal
    let lipides: Decimal
}

struct ResumeActiviteDTO: Content {
    let nombreSeances: Int
    let dureeTotaleMinutes: Int
    let caloriesBrulees: Decimal
}

struct AvancementObjectifDTO: Content {
    let id: UUID
    let type: TypeObjectif
    let unite: UniteObjectif
    let valeurCible: Decimal
    let valeurActuelle: Decimal
    let pourcentage: Double
    let atteint: Bool
}