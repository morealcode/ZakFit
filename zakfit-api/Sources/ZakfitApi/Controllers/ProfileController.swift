import Fluent
import Foundation
import JWT
import Vapor

struct ProfileController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let protected = routes.grouped(
            SessionTokenDTO.authenticator(),
            SessionTokenDTO.guardMiddleware()
        )

        protected.get("api", "profile", use: getProfile)
        protected.patch("api", "profile", use: updateProfile)
        protected.delete("api", "profile", use: deleteProfile)
    }

    private func getProfile(req: Request) async throws -> ProfilResponseDTO {
        let token = try req.auth.require(SessionTokenDTO.self)

        guard let utilisateur = try await Utilisateur.find(token.userId, on: req.db) else {
            throw Abort(.unauthorized)
        }

        return try makeResponse(for: utilisateur)
    }

    private func updateProfile(req: Request) async throws -> ProfilResponseDTO {
        let token = try req.auth.require(SessionTokenDTO.self)

        guard let utilisateur = try await Utilisateur.find(token.userId, on: req.db) else {
            throw Abort(.unauthorized)
        }

        let input = try req.content.decode(ModifierProfilRequestDTO.self)

        guard input.nom != nil
            || input.prenom != nil
            || input.email != nil
            || input.tailleCm != nil
            || input.poidsKg != nil
            || input.motDePasseActuel != nil
            || input.nouveauMotDePasse != nil
            || input.confirmationMotDePasse != nil
        else {
            throw Abort(.badRequest, reason: "Aucune information à modifier.")
        }

        if let nom = input.nom {
            let valeur = nom.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !valeur.isEmpty else {
                throw Abort(.badRequest, reason: "Le nom ne peut pas être vide.")
            }
            utilisateur.nom = valeur
        }

        if let prenom = input.prenom {
            let valeur = prenom.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !valeur.isEmpty else {
                throw Abort(.badRequest, reason: "Le prénom ne peut pas être vide.")
            }
            utilisateur.prenom = valeur
        }

        if let nouvelEmail = input.email {
            let email = nouvelEmail
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased()

            let pattern = #"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$"#
            guard email.range(
                of: pattern,
                options: [.regularExpression, .caseInsensitive]
            ) != nil else {
                throw Abort(.badRequest, reason: "Format d’adresse email invalide.")
            }

            let autreUtilisateur = try await Utilisateur.query(on: req.db)
                .filter(\.$email == email)
                .first()

            let memeUtilisateur = try autreUtilisateur?.requireID() == utilisateur.requireID()

            guard autreUtilisateur == nil || memeUtilisateur else {
                throw Abort(
                    .conflict,
                    reason: "Cette adresse email est déjà utilisée."
                )
            }

            utilisateur.email = email
        }

        if let taille = input.tailleCm {
            guard taille > 0 else {
                throw Abort(.badRequest, reason: "La taille doit être supérieure à zéro.")
            }
            utilisateur.tailleCm = taille
        }

        if let poids = input.poidsKg {
            guard poids > 0 else {
                throw Abort(.badRequest, reason: "Le poids doit être supérieur à zéro.")
            }
            utilisateur.poidsKg = poids
        }

        let changementDeMotDePasse =
            input.motDePasseActuel != nil
            || input.nouveauMotDePasse != nil
            || input.confirmationMotDePasse != nil

        if changementDeMotDePasse {
            guard let actuel = input.motDePasseActuel,
                  let nouveau = input.nouveauMotDePasse,
                  let confirmation = input.confirmationMotDePasse else {
                throw Abort(.badRequest, reason: "Tous les champs de mot de passe sont requis.")
            }

            let motDePasseValide = try await req.password.async.verify(
                actuel,
                created: utilisateur.motDePasseHash
            )

            guard motDePasseValide else {
                throw Abort(.unauthorized, reason: "Le mot de passe actuel est incorrect.")
            }

            guard nouveau.count >= 8 else {
                throw Abort(.badRequest, reason: "Le nouveau mot de passe doit contenir au moins 8 caractères.")
            }

            guard nouveau == confirmation else {
                throw Abort(.badRequest, reason: "Les mots de passe ne correspondent pas.")
            }

            utilisateur.motDePasseHash = try await req.password.async.hash(nouveau)
        }

        try await utilisateur.save(on: req.db)
        return try makeResponse(for: utilisateur)
    }

    private func deleteProfile(req: Request) async throws -> HTTPStatus {
        let token = try req.auth.require(SessionTokenDTO.self)
        let input = try req.content.decode(SupprimerCompteRequestDTO.self)

        guard let utilisateur = try await Utilisateur.find(token.userId, on: req.db) else {
            throw Abort(.notFound, reason: "Compte introuvable.")
        }

        let motDePasseValide = try await req.password.async.verify(
            input.motDePasseActuel,
            created: utilisateur.motDePasseHash
        )

        guard motDePasseValide else {
            throw Abort(.unauthorized, reason: "Le mot de passe actuel est incorrect.")
        }

        try await utilisateur.delete(on: req.db)
        return .noContent
    }

    private func makeResponse(for utilisateur: Utilisateur) throws -> ProfilResponseDTO {
        ProfilResponseDTO(
            id: try utilisateur.requireID(),
            nom: utilisateur.nom,
            prenom: utilisateur.prenom,
            email: utilisateur.email,
            tailleCm: utilisateur.tailleCm,
            poidsKg: utilisateur.poidsKg
        )
    }
}