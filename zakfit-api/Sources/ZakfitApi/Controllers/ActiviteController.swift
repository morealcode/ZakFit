import Fluent
import Foundation
import JWT
import Vapor

struct ActiviteController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let protected = routes.grouped(
            SessionTokenDTO.authenticator(),
            SessionTokenDTO.guardMiddleware()
        )

        protected.post("api", "activites", use: create)
        protected.get("api", "activites", use: list)
        protected.patch("api", "activites", ":activiteID", use: update)
        protected.delete("api", "activites", ":activiteID", use: delete)
    }

    private func create(req: Request) async throws -> ActiviteResponseDTO {
        let token = try req.auth.require(SessionTokenDTO.self)
        let input = try req.content.decode(ActiviteRequestDTO.self)

        try validate(input)
        let dateHeure = try parseISO8601(input.dateHeure)

        let activite = Activite()
        activite.$utilisateur.id = token.userId
        activite.type = input.type
        activite.dateHeure = dateHeure
        activite.dureeMinutes = input.dureeMinutes
        activite.caloriesBrulees = input.caloriesBrulees

        try await activite.save(on: req.db)
        return try makeResponse(for: activite)
    }

    private func list(req: Request) async throws -> [ActiviteResponseDTO] {
        let token = try req.auth.require(SessionTokenDTO.self)
        let query = try req.query.decode(ActiviteQueryDTO.self)

        guard let jour = query.date,
              let debut = parseDay(jour),
              let lendemain = Calendar(identifier: .gregorian)
                .date(byAdding: .day, value: 1, to: debut) else {
            throw Abort(
                .badRequest,
                reason: "Le paramètre date doit respecter le format YYYY-MM-DD."
            )
        }

        let activites = try await Activite.query(on: req.db)
            .filter(\.$utilisateur.$id == token.userId)
            .filter(\.$dateHeure >= debut)
            .filter(\.$dateHeure < lendemain)
            .sort(\.$dateHeure)
            .all()

        return try activites.map { try makeResponse(for: $0) }
    }

    private func update(req: Request) async throws -> ActiviteResponseDTO {
        let token = try req.auth.require(SessionTokenDTO.self)
        let activiteID = try req.parameters.require("activiteID", as: UUID.self)
        let input = try req.content.decode(ActiviteRequestDTO.self)

        try validate(input)
        let dateHeure = try parseISO8601(input.dateHeure)

        guard let activite = try await Activite.query(on: req.db)
            .filter(\.$id == activiteID)
            .filter(\.$utilisateur.$id == token.userId)
            .first() else {
            throw Abort(.notFound, reason: "Activité introuvable.")
        }

        activite.type = input.type
        activite.dateHeure = dateHeure
        activite.dureeMinutes = input.dureeMinutes
        activite.caloriesBrulees = input.caloriesBrulees

        try await activite.save(on: req.db)
        return try makeResponse(for: activite)
    }

    private func delete(req: Request) async throws -> HTTPStatus {
        let token = try req.auth.require(SessionTokenDTO.self)
        let activiteID = try req.parameters.require("activiteID", as: UUID.self)

        guard let activite = try await Activite.query(on: req.db)
            .filter(\.$id == activiteID)
            .filter(\.$utilisateur.$id == token.userId)
            .first() else {
            throw Abort(.notFound, reason: "Activité introuvable.")
        }

        try await activite.delete(on: req.db)
        return .noContent
    }

    private func validate(_ input: ActiviteRequestDTO) throws {
        guard input.dureeMinutes > 0 else {
            throw Abort(.badRequest, reason: "La durée doit être supérieure à zéro.")
        }

        if let calories = input.caloriesBrulees, calories < 0 {
            throw Abort(.badRequest, reason: "Les calories brûlées ne peuvent pas être négatives.")
        }
    }

    private func makeResponse(for activite: Activite) throws -> ActiviteResponseDTO {
        ActiviteResponseDTO(
            id: try activite.requireID(),
            type: activite.type,
            dateHeure: ISO8601DateFormatter().string(from: activite.dateHeure),
            dureeMinutes: activite.dureeMinutes,
            caloriesBrulees: activite.caloriesBrulees
        )
    }

    private func parseISO8601(_ value: String) throws -> Date {
        let formatter = ISO8601DateFormatter()

        if let date = formatter.date(from: value) {
            return date
        }

        formatter.formatOptions.insert(.withFractionalSeconds)

        guard let date = formatter.date(from: value) else {
            throw Abort(.badRequest, reason: "dateHeure doit être une date ISO-8601.")
        }

        return date
    }

    private func parseDay(_ value: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.isLenient = false
        return formatter.date(from: value)
    }
}