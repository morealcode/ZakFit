//
//  Objectif.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation

nonisolated enum TypeObjectif: String, Codable, CaseIterable, Sendable {
    case caloriesQuotidiennes = "calories_quotidiennes"
    case activitePhysique = "activite_physique"
}

nonisolated enum UniteObjectif: String, Codable, CaseIterable, Sendable {
    case kcalJour = "kcal_jour"
    case minutesSemaine = "minutes_semaine"
    case seancesSemaine = "seances_semaine"
    case kcalSemaine = "kcal_semaine"
}

nonisolated struct ObjectifDTO: Decodable, Identifiable, Sendable {
    let id: UUID
    let type: TypeObjectif
    let valeurCible: Decimal
    let unite: UniteObjectif
}

nonisolated struct EnregistrerObjectifRequestDTO: Encodable, Sendable {
    let type: TypeObjectif
    let valeurCible: Decimal
    let unite: UniteObjectif
}

nonisolated struct AvancementObjectifDTO: Decodable, Sendable {
    let id: UUID
    let type: TypeObjectif
    let unite: UniteObjectif
    let valeurCible: Decimal
    let valeurActuelle: Decimal
    let pourcentage: Double
    let atteint: Bool
}

nonisolated struct TableauDeBordObjectifsDTO: Decodable, Sendable {
    let objectifs: [AvancementObjectifDTO]
}
