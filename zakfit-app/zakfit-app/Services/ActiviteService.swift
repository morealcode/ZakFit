//
//  ActiviteService.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation

nonisolated struct ActiviteService: Sendable {
    private let api = APIClient()
    private let tokenStore = KeychainTokenStore()

    private func token() throws -> String {
        guard let token = try tokenStore.read() else {
            throw APIClientError.httpStatus(401, "Session expirée.")
        }
        return token
    }

    func charger(date: String) async throws -> [ActiviteDTO] {
        try await api.get(
            "api/activites",
            token: token(),
            queryItems: [URLQueryItem(name: "date", value: date)]
        )
    }

    func creer(_ input: ActiviteRequestDTO) async throws -> ActiviteDTO {
        try await api.post("api/activites", body: input, token: token())
    }

    func modifier(
        id: UUID,
        input: ActiviteRequestDTO
    ) async throws -> ActiviteDTO {
        try await api.patch(
            "api/activites/\(id.uuidString)",
            body: input,
            token: token()
        )
    }

    func supprimer(id: UUID) async throws {
        try await api.delete("api/activites/\(id.uuidString)", token: token())
    }
}
