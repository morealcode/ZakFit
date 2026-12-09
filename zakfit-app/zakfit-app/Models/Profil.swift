//
//  Profil.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation

nonisolated struct ProfilDTO: Decodable, Sendable, Identifiable {
    let id: UUID
    let nom: String
    let prenom: String
    let email: String
    let tailleCm: Decimal?
    let poidsKg: Decimal?
}

nonisolated struct ModifierProfilRequestDTO: Encodable, Sendable {
    let nom: String?
    let prenom: String?
    let email: String?
    let tailleCm: Decimal?
    let poidsKg: Decimal?
    let motDePasseActuel: String?
    let nouveauMotDePasse: String?
    let confirmationMotDePasse: String?
}
