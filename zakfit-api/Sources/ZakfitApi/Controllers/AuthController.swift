import Fluent
import Foundation
import JWT
import Vapor

struct AuthController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let auth = routes.grouped("api", "auth")

        auth.post("register", use: register)
        auth.post("login", use: login)

        let protected = auth.grouped(
            SessionTokenDTO.authenticator(),
            SessionTokenDTO.guardMiddleware()
        )
        protected.get("me", use: me)
    }

    private func register(req: Request) async throws -> AuthResponseDTO {
        let input = try req.content.decode(InscriptionRequestDTO.self)
        let email = input.email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let emailPattern = #"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$"#
        guard email.range(
            of: emailPattern,
            options: [.regularExpression, .caseInsensitive]
        ) != nil else {
            throw Abort(.badRequest, reason: "Format d’adresse email invalide.")
        }

        guard input.motDePasse.count >= 8 else {
            throw Abort(.badRequest, reason: "Le mot de passe doit contenir au moins 8 caractères.")
        }

        let existingUser = try await Utilisateur.query(on: req.db)
            .filter(\.$email == email)
            .first()

        guard existingUser == nil else {
            throw Abort(.conflict, reason: "Cette adresse email est déjà utilisée.")
        }

        let passwordHash = try await req.password.async.hash(input.motDePasse)

        let utilisateur = Utilisateur()
        utilisateur.nom = input.nom
        utilisateur.prenom = input.prenom
        utilisateur.email = email
        utilisateur.motDePasseHash = passwordHash

        try await utilisateur.save(on: req.db)

        return try await makeAuthResponse(for: utilisateur, on: req)
    }

    private func login(req: Request) async throws -> AuthResponseDTO {
        let input = try req.content.decode(ConnexionRequestDTO.self)
        let email = input.email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard let utilisateur = try await Utilisateur.query(on: req.db)
            .filter(\.$email == email)
            .first()
        else {
            throw Abort(.unauthorized, reason: "Email ou mot de passe invalide.")
        }

        let passwordIsValid = try await req.password.async.verify(
            input.motDePasse,
            created: utilisateur.motDePasseHash
        )

        guard passwordIsValid else {
            throw Abort(.unauthorized, reason: "Email ou mot de passe invalide.")
        }

        return try await makeAuthResponse(for: utilisateur, on: req)
    }

    private func me(req: Request) async throws -> UtilisateurPublicDTO {
        let token = try req.auth.require(SessionTokenDTO.self)

        guard let utilisateur = try await Utilisateur.find(token.userId, on: req.db) else {
            throw Abort(.unauthorized)
        }

        return try publicDTO(for: utilisateur)
    }

    private func makeAuthResponse(
        for utilisateur: Utilisateur,
        on req: Request
    ) async throws -> AuthResponseDTO {
        let userId = try utilisateur.requireID()
        let token = try await req.jwt.sign(SessionTokenDTO(userId: userId))

        return AuthResponseDTO(
            token: token,
            utilisateur: try publicDTO(for: utilisateur)
        )
    }

    private func publicDTO(for utilisateur: Utilisateur) throws -> UtilisateurPublicDTO {
        UtilisateurPublicDTO(
            id: try utilisateur.requireID(),
            nom: utilisateur.nom,
            prenom: utilisateur.prenom,
            email: utilisateur.email
        )
    }
}