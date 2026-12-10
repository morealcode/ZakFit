//
//  Activite.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation

nonisolated enum TypeActivite: String, Codable, CaseIterable, Sendable {
    case cardio
    case musculation
    case yoga
    case marche

    var titre: String {
        switch self {
        case .cardio: "Cardio"
        case .musculation: "Musculation"
        case .yoga: "Yoga"
        case .marche: "Marche"
        }
    }

    var symbole: String {
        switch self {
        case .cardio: "heart.fill"
        case .musculation: "dumbbell.fill"
        case .yoga: "figure.mind.and.body"
        case .marche: "figure.walk"
        }
    }
}

nonisolated struct ActiviteDTO: Decodable, Identifiable, Hashable, Sendable {
    let id: UUID
    let type: TypeActivite
    let dateHeure: String
    let dureeMinutes: Int
    let caloriesBrulees: Decimal?
}

nonisolated struct ActiviteRequestDTO: Encodable, Sendable {
    let type: TypeActivite
    let dateHeure: String
    let dureeMinutes: Int
    let caloriesBrulees: Decimal?
}
