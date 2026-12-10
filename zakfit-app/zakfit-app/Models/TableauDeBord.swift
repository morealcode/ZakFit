//
//  TableauDeBord.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation

nonisolated struct TableauDeBordDTO: Decodable, Sendable {
    let date: String
    let nutrition: NutritionJournaliereDTO
    let activite: ResumeActiviteDTO
    let objectifs: [AvancementObjectifDTO]
}

nonisolated struct NutritionJournaliereDTO: Decodable, Sendable {
    let calories: Decimal
    let proteines: Decimal
    let glucides: Decimal
    let lipides: Decimal
}

nonisolated struct ResumeActiviteDTO: Decodable, Sendable {
    let nombreSeances: Int
    let dureeTotaleMinutes: Int
    let caloriesBrulees: Decimal
}
