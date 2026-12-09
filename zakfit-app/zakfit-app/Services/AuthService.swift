//
//  AuthService.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation

struct AuthService: Sendable {
    private let api = APIClient()
    private let tokenStore = KeychainTokenStore()

    func register(_ input: InscriptionRequest) async throws -> UtilisateurDTO {
        let response: AuthResponse = try await api.post(
            "api/auth/register",
            body: input
        )
        try tokenStore.save(response.token)
        return response.utilisateur
    }

    func login(_ input: ConnexionRequest) async throws -> UtilisateurDTO {
        let response: AuthResponse = try await api.post(
            "api/auth/login",
            body: input
        )
        try tokenStore.save(response.token)
        return response.utilisateur
    }

    func restoreSession() async throws -> UtilisateurDTO? {
        guard let token = try tokenStore.read() else {
            return nil
        }

        do {
            let user: UtilisateurDTO = try await api.get(
                "api/auth/me",
                token: token
            )
            return user
        } catch let error as APIClientError where error.statusCode == 401 {
            try tokenStore.delete()
            return nil
        }
    }

    func logout() throws {
        try tokenStore.delete()
    }
}
