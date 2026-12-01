import Fluent
import Foundation
import JWT
import Vapor

struct RepasController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let protected = routes.grouped(
            SessionTokenDTO.authenticator(),
            SessionTokenDTO.guardMiddleware()
        )

        protected.post("api", "repas", use: create)
        protected.get("api", "repas", use: list)
        protected.patch("api", "repas", ":repasID", use: update)
        protected.delete("api", "repas", ":repasID", use: delete)
    }

    private func create(req: Request) async throws -> RepasResponseDTO {
        let token = try req.auth.require(SessionTokenDTO.self)
        let input = try req.content.decode(CreerRepasRequestDTO.self)

        guard !input.lignes.isEmpty else {
            throw Abort(.badRequest, reason: "Un repas doit contenir au moins un aliment.")
        }

        for ligne in input.lignes where ligne.quantiteGrammes <= 0 {
            throw Abort(.badRequest, reason: "Chaque quantité doit être supérieure à zéro.")
        }

        let dateHeure = try parseISO8601(input.dateHeure)

        let repasID = try await req.db.transaction { database in
            let repas = Repas()
            repas.$utilisateur.id = token.userId
            repas.dateHeure = dateHeure
            repas.type = input.type

            try await repas.save(on: database)
            let id = try repas.requireID()

            for ligneInput in input.lignes {
                guard try await Aliment.find(ligneInput.alimentId, on: database) != nil else {
                    throw Abort(.badRequest, reason: "Un aliment sélectionné est introuvable.")
                }

                let ligne = LigneRepas()
                ligne.$repas.id = id
                ligne.$aliment.id = ligneInput.alimentId
                ligne.quantiteGrammes = ligneInput.quantiteGrammes

                try await ligne.save(on: database)
            }

            return id
        }

        let query = Repas.query(on: req.db)
            .filter(\.$id == repasID)
            .with(\.$lignes) { lignes in
                lignes.with(\.$aliment)
            }

        guard let repas = try await query.first() else {
            throw Abort(
                .internalServerError,
                reason: "Le repas enregistré est introuvable."
            )
        }

        return try makeResponse(for: repas)
    }

    private func list(req: Request) async throws -> [RepasResponseDTO] {
        let token = try req.auth.require(SessionTokenDTO.self)
        let query = try req.query.decode(RepasQueryDTO.self)

        guard let jour = query.date,
              let debut = parseDay(jour),
              let lendemain = Calendar(identifier: .gregorian)
                  .date(byAdding: .day, value: 1, to: debut) else {
            throw Abort(.badRequest, reason: "Le paramètre date doit respecter le format YYYY-MM-DD.")
        }

        let repas = try await Repas.query(on: req.db)
            .filter(\.$utilisateur.$id == token.userId)
            .filter(\.$dateHeure >= debut)
            .filter(\.$dateHeure < lendemain)
            .sort(\.$dateHeure)
            .with(\.$lignes) { lignes in
                lignes.with(\.$aliment)
            }
            .all()

        return try repas.map { try makeResponse(for: $0) }
    }

    private func update(req: Request) async throws -> RepasResponseDTO {
        let token = try req.auth.require(SessionTokenDTO.self)
        let repasID = try req.parameters.require("repasID", as: UUID.self)
        let input = try req.content.decode(CreerRepasRequestDTO.self)

        guard !input.lignes.isEmpty else {
            throw Abort(.badRequest, reason: "Un repas doit contenir au moins un aliment.")
        }

        for ligne in input.lignes where ligne.quantiteGrammes <= 0 {
            throw Abort(.badRequest, reason: "Chaque quantité doit être supérieure à zéro.")
        }

        let dateHeure = try parseISO8601(input.dateHeure)

        try await req.db.transaction { database in
            guard let repas = try await Repas.query(on: database)
                .filter(\.$id == repasID)
                .filter(\.$utilisateur.$id == token.userId)
                .first()
            else {
                throw Abort(.notFound, reason: "Repas introuvable.")
            }

            // Vérifier les aliments avant de remplacer les lignes.
            for ligneInput in input.lignes {
                guard try await Aliment.find(ligneInput.alimentId, on: database) != nil else {
                    throw Abort(.badRequest, reason: "Un aliment sélectionné est introuvable.")
                }
            }

            repas.dateHeure = dateHeure
            repas.type = input.type
            try await repas.save(on: database)

            try await LigneRepas.query(on: database)
                .filter(\.$repas.$id == repasID)
                .delete()

            for ligneInput in input.lignes {
                let ligne = LigneRepas()
                ligne.$repas.id = repasID
                ligne.$aliment.id = ligneInput.alimentId
                ligne.quantiteGrammes = ligneInput.quantiteGrammes
                try await ligne.save(on: database)
            }
        }

        let query = Repas.query(on: req.db)
            .filter(\.$id == repasID)
            .filter(\.$utilisateur.$id == token.userId)
            .with(\.$lignes) { lignes in
                lignes.with(\.$aliment)
            }

        guard let repas = try await query.first() else {
            throw Abort(
                .internalServerError,
                reason: "Le repas modifié est introuvable."
            )
        }

        return try makeResponse(for: repas)
    }

    private func delete(req: Request) async throws -> HTTPStatus {
        let token = try req.auth.require(SessionTokenDTO.self)
        let repasID = try req.parameters.require("repasID", as: UUID.self)

        try await req.db.transaction { database in
            guard let repas = try await Repas.query(on: database)
                .filter(\.$id == repasID)
                .filter(\.$utilisateur.$id == token.userId)
                .first()
            else {
                throw Abort(.notFound, reason: "Repas introuvable.")
            }

            try await LigneRepas.query(on: database)
                .filter(\.$repas.$id == repasID)
                .delete()

            try await repas.delete(on: database)
        }

        return .noContent
    }

    private func makeResponse(for repas: Repas) throws -> RepasResponseDTO {
        var calories = Decimal.zero
        var proteines = Decimal.zero
        var glucides = Decimal.zero
        var lipides = Decimal.zero

        let lignes = try repas.lignes.map { ligne -> LigneRepasResponseDTO in
            let aliment = ligne.aliment
            let proportion = ligne.quantiteGrammes / Decimal(100)

            calories += aliment.caloriesPour100g * proportion
            proteines += aliment.proteinesPour100g * proportion
            glucides += aliment.glucidesPour100g * proportion
            lipides += aliment.lipidesPour100g * proportion

            return LigneRepasResponseDTO(
                aliment: try makeAlimentResponse(for: aliment),
                quantiteGrammes: ligne.quantiteGrammes
            )
        }

        return RepasResponseDTO(
            id: try repas.requireID(),
            dateHeure: ISO8601DateFormatter().string(from: repas.dateHeure),
            type: repas.type,
            lignes: lignes,
            nutrition: NutritionResponseDTO(
                calories: calories,
                proteines: proteines,
                glucides: glucides,
                lipides: lipides
            )
        )
    }

    private func makeAlimentResponse(for aliment: Aliment) throws -> AlimentResponseDTO {
        AlimentResponseDTO(
            id: try aliment.requireID(),
            nom: aliment.nom,
            caloriesPour100g: aliment.caloriesPour100g,
            proteinesPour100g: aliment.proteinesPour100g,
            glucidesPour100g: aliment.glucidesPour100g,
            lipidesPour100g: aliment.lipidesPour100g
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