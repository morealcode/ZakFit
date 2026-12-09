//
//  APIClient.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation

enum APIClientError: Error, LocalizedError, Sendable {
    case invalidResponse
    case httpStatus(Int, String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "La réponse du serveur est invalide."
        case .httpStatus(_, let reason):
            return reason
        }
    }

    var statusCode: Int? {
        guard case .httpStatus(let status, _) = self else { return nil }
        return status
    }
}

nonisolated private struct APIErrorResponse: Decodable {
    let reason: String?
}

struct APIClient: Sendable {
    let baseURL = URL(string: "http://localhost:8080")!

    func get<Response: Decodable & Sendable>(
        _ path: String,
        token: String? = nil,
        queryItems: [URLQueryItem] = []
    ) async throws -> Response {
        try await send(
            path,
            method: "GET",
            token: token,
            queryItems: queryItems
        )
    }

    func post<Body: Encodable & Sendable, Response: Decodable & Sendable>(
        _ path: String,
        body: Body,
        token: String? = nil
    ) async throws -> Response {
        let data = try JSONEncoder().encode(body)
        return try await send(path, method: "POST", body: data, token: token)
    }

    private func send<Response: Decodable & Sendable>(
        _ path: String,
        method: String,
        body: Data? = nil,
        token: String? = nil,
        queryItems: [URLQueryItem] = []
    ) async throws -> Response {
        let data = try await perform(
            path,
            method: method,
            body: body,
            token: token,
            queryItems: queryItems
        )
        return try JSONDecoder().decode(Response.self, from: data)
    }

    private func perform(
        _ path: String,
        method: String,
        body: Data? = nil,
        token: String? = nil,
        queryItems: [URLQueryItem] = []
    ) async throws -> Data {
        guard var components = URLComponents(
            url: baseURL.appending(path: path),
            resolvingAgainstBaseURL: false
        ) else {
            throw APIClientError.invalidResponse
        }

        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }

        guard let url = components.url else {
            throw APIClientError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let response = response as? HTTPURLResponse else {
            throw APIClientError.invalidResponse
        }

        guard (200..<300).contains(response.statusCode) else {
            let apiError = try? JSONDecoder().decode(APIErrorResponse.self, from: data)
            throw APIClientError.httpStatus(
                response.statusCode,
                apiError?.reason ?? "Une erreur est survenue."
            )
        }

        return data
    }
    
    func patch<Body: Encodable & Sendable, Response: Decodable & Sendable>(
        _ path: String,
        body: Body,
        token: String
    ) async throws -> Response {
        try await send(
            path,
            method: "PATCH",
            body: JSONEncoder().encode(body),
            token: token
        )
    }

    func delete(_ path: String, token: String) async throws {
        _ = try await perform(path, method: "DELETE", token: token)
    }

    func delete<Body: Encodable & Sendable>(
        _ path: String,
        body: Body,
        token: String
    ) async throws {
        _ = try await perform(
            path,
            method: "DELETE",
            body: JSONEncoder().encode(body),
            token: token
        )
    }
}
