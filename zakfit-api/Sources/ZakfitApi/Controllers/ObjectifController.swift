import Fluent
import Foundation
import JWT
import Vapor

struct ObjectifController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let protected = routes.grouped(
            SessionTokenDTO.authenticator(),
            SessionTokenDTO.guardMiddleware()
        )

        protected.get("api", "objectifs", use: list)
        protected.post("api", "objectifs", use: create)
        protected.patch("api", "objectifs", ":objectifID", use: update)
        protected.delete("api", "objectifs", ":objectifID", use: delete)
    }

    private func list(req: Request) async throws -> [ObjectifResponseDTO] {
        let token = try req.auth.require(SessionTokenDTO.self)
        let objectifs = try await Objectif.query(on: req.db)
            .filter(\.$utilisateur.$id == token.userId)
            .all()

        return try objectifs.map { try makeResponse(for: $0) }
    }

    private func create(req: Request) async throws -> ObjectifResponseDTO {
        let token = try req.auth.require(SessionTokenDTO.self)
        let input = try req.content.decode(EnregistrerObjectifRequestDTO.self)

        try validate(input)

        let objectif = Objectif()
        objectif.$utilisateur.id = token.userId
        objectif.type = input.type
        objectif.valeurCible = input.valeurCible
        objectif.unite = input.unite

        try await objectif.save(on: req.db)
        return try makeResponse(for: objectif)
    }

    private func update(req: Request) async throws -> ObjectifResponseDTO {
        let token = try req.auth.require(SessionTokenDTO.self)
        let input = try req.content.decode(EnregistrerObjectifRequestDTO.self)
        let objectif = try await findOwnedGoal(req: req, userID: token.userId)

        try validate(input)

        objectif.type = input.type
        objectif.valeurCible = input.valeurCible
        objectif.unite = input.unite

        try await objectif.save(on: req.db)
        return try makeResponse(for: objectif)
    }

    private func delete(req: Request) async throws -> HTTPStatus {
        let token = try req.auth.require(SessionTokenDTO.self)
        let objectif = try await findOwnedGoal(req: req, userID: token.userId)

        try await objectif.delete(on: req.db)
        return .noContent
    }

    private func findOwnedGoal(req: Request, userID: UUID) async throws -> Objectif {
        guard let rawID = req.parameters.get("objectifID"),
              let id = UUID(uuidString: rawID),
              let objectif = try await Objectif.find(id, on: req.db),
              objectif.$utilisateur.id == userID else {
            throw Abort(.notFound, reason: "Objectif introuvable.")
        }

        return objectif
    }

    private func validate(_ input: EnregistrerObjectifRequestDTO) throws {
        guard input.valeurCible > 0 else {
            throw Abort(.badRequest, reason: "La valeur cible doit être supérieure à zéro.")
        }

        switch input.type {
        case .caloriesQuotidiennes:
            guard input.unite == .kcalJour else {
                throw Abort(.badRequest, reason: "Un objectif calorique quotidien doit utiliser kcal_jour.")
            }
        case .activitePhysique:
            guard input.unite != .kcalJour else {
                throw Abort(.badRequest, reason: "L’unité choisie ne correspond pas à un objectif d’activité.")
            }
        }
    }

    private func makeResponse(for objectif: Objectif) throws -> ObjectifResponseDTO {
        ObjectifResponseDTO(
            id: try objectif.requireID(),
            type: objectif.type,
            valeurCible: objectif.valeurCible,
            unite: objectif.unite
        )
    }
}