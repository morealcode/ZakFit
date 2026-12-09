//
//  ProfileService.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation

nonisolated struct ProfileService: Sendable {
    private let api = APIClient()
    private let tokenStore = KeychainTokenStore()

    private func token() throws -> String {
        guard let token = try tokenStore.read() else {
            throw APIClientError.httpStatus(401, "Session expirée.")
        }
        return token
    }

    func load() async throws -> ProfilDTO {
        try await api.get("api/profile", token: token())
    }

    func update(_ input: ModifierProfilRequestDTO) async throws -> ProfilDTO {
        try await api.patch("api/profile", body: input, token: token())
    }
}
