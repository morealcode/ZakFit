//
//  ObjectifService.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation

nonisolated struct ObjectifService: Sendable {
    private let api = APIClient()
    private let tokenStore = KeychainTokenStore()

    private func token() throws -> String {
        guard let token = try tokenStore.read() else {
            throw APIClientError.httpStatus(401, "Session expirée.")
        }
        return token
    }

    func load() async throws -> [ObjectifDTO] {
        try await api.get("api/objectifs", token: token())
    }

    func loadProgression(date: String) async throws -> [AvancementObjectifDTO] {
        let response: TableauDeBordObjectifsDTO = try await api.get(
            "api/tableau-de-bord",
            token: token(),
            queryItems: [URLQueryItem(name: "date", value: date)]
        )
        return response.objectifs
    }

    func create(_ input: EnregistrerObjectifRequestDTO) async throws -> ObjectifDTO {
        try await api.post("api/objectifs", body: input, token: token())
    }

    func update(
        id: UUID,
        input: EnregistrerObjectifRequestDTO
    ) async throws -> ObjectifDTO {
        try await api.patch(
            "api/objectifs/\(id.uuidString)",
            body: input,
            token: token()
        )
    }

    func delete(id: UUID) async throws {
        try await api.delete("api/objectifs/\(id.uuidString)", token: token())
    }
}
