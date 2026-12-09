//
//  RepasService.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation

nonisolated struct RepasService: Sendable {
    private let api = APIClient()
    private let tokenStore = KeychainTokenStore()

    private func token() throws -> String {
        guard let token = try tokenStore.read() else {
            throw APIClientError.httpStatus(401, "Session expirée.")
        }
        return token
    }

    func repas(date: String) async throws -> [RepasDTO] {
        try await api.get(
            "api/repas",
            token: token(),
            queryItems: [URLQueryItem(name: "date", value: date)]
        )
    }

    func rechercherAliments(_ recherche: String) async throws -> [AlimentDTO] {
        try await api.get(
            "api/aliments",
            token: token(),
            queryItems: [URLQueryItem(name: "recherche", value: recherche)]
        )
    }

    func creer(_ input: CreerRepasRequestDTO) async throws -> RepasDTO {
        try await api.post("api/repas", body: input, token: token())
    }

    func modifier(
        id: UUID,
        input: CreerRepasRequestDTO
    ) async throws -> RepasDTO {
        try await api.patch(
            "api/repas/\(id.uuidString)",
            body: input,
            token: token()
        )
    }

    func supprimer(id: UUID) async throws {
        try await api.delete("api/repas/\(id.uuidString)", token: token())
    }
}
