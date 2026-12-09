//
//  Repas.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation

nonisolated enum TypeRepas: String, Codable, CaseIterable, Sendable {
    case petitDejeuner = "petit_dejeuner"
    case dejeuner
    case diner
    case collation

    var titre: String {
        switch self {
        case .petitDejeuner: "Petit-déjeuner"
        case .dejeuner: "Déjeuner"
        case .diner: "Dîner"
        case .collation: "Collation"
        }
    }
}

nonisolated struct AlimentDTO: Decodable, Identifiable, Hashable, Sendable {
    let id: UUID
    let nom: String
    let caloriesPour100g: Decimal
    let proteinesPour100g: Decimal
    let glucidesPour100g: Decimal
    let lipidesPour100g: Decimal
}

nonisolated struct LigneRepasDTO: Decodable, Hashable, Sendable {
    let aliment: AlimentDTO
    let quantiteGrammes: Decimal

    var calories: Decimal {
        aliment.caloriesPour100g * quantiteGrammes / 100
    }
}

nonisolated struct NutritionRepasDTO: Decodable, Hashable, Sendable {
    let calories: Decimal
    let proteines: Decimal
    let glucides: Decimal
    let lipides: Decimal
}

nonisolated struct RepasDTO: Decodable, Identifiable, Hashable, Sendable {
    let id: UUID
    let dateHeure: String
    let type: TypeRepas
    let lignes: [LigneRepasDTO]
    let nutrition: NutritionRepasDTO
}

nonisolated struct CreerLigneRepasRequestDTO: Encodable, Sendable {
    let alimentId: UUID
    let quantiteGrammes: Decimal
}

nonisolated struct CreerRepasRequestDTO: Encodable, Sendable {
    let type: TypeRepas
    let dateHeure: String
    let lignes: [CreerLigneRepasRequestDTO]
}
