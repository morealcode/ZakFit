//
//  AuthDTOs.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation

nonisolated struct InscriptionRequest: Encodable, Sendable {
    let nom: String
    let prenom: String
    let email: String
    let motDePasse: String
}

nonisolated struct ConnexionRequest: Encodable, Sendable {
    let email: String
    let motDePasse: String
}

nonisolated struct UtilisateurDTO: Decodable, Identifiable, Sendable {
    let id: UUID
    let nom: String
    let prenom: String
    let email: String
}

nonisolated struct AuthResponse: Decodable, Sendable {
    let token: String
    let utilisateur: UtilisateurDTO
}
