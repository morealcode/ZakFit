//
//  TableauDeBordService.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation

nonisolated struct TableauDeBordService: Sendable {
    private let api = APIClient()
    private let tokenStore = KeychainTokenStore()

    private func token() throws -> String {
        guard let token = try tokenStore.read() else {
            throw APIClientError.httpStatus(401, "Session expirée.")
        }
        return token
    }

    func charger(date: String) async throws -> TableauDeBordDTO {
        try await api.get(
            "api/tableau-de-bord",
            token: token(),
            queryItems: [URLQueryItem(name: "date", value: date)]
        )
    }
}
