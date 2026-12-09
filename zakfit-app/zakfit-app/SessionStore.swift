//
//  SessionStore.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Observation
import Foundation

@MainActor
@Observable
final class SessionStore {
    private(set) var utilisateur: UtilisateurDTO?
    private(set) var restaurationEnCours = true
    private(set) var erreur: String?

    private let authService = AuthService()

    var estConnecte: Bool {
        utilisateur != nil
    }

    func restaurerSession() async {
        defer { restaurationEnCours = false }

        do {
            utilisateur = try await authService.restoreSession()
        } catch {
            erreur = error.localizedDescription
        }
    }

    func inscrire(
        nom: String,
        prenom: String,
        email: String,
        motDePasse: String
    ) async throws {
        utilisateur = try await authService.register(
            InscriptionRequest(
                nom: nom,
                prenom: prenom,
                email: email,
                motDePasse: motDePasse
            )
        )
    }

    func connecter(email: String, motDePasse: String) async throws {
        utilisateur = try await authService.login(
            ConnexionRequest(email: email, motDePasse: motDePasse)
        )
    }

    func deconnecter() {
        do {
            try authService.logout()
            utilisateur = nil
            erreur = nil
        } catch {
            erreur = error.localizedDescription
        }
    }
    
    func actualiserUtilisateur(_ profil: ProfilDTO) {
        utilisateur = UtilisateurDTO(
            id: profil.id,
            nom: profil.nom,
            prenom: profil.prenom,
            email: profil.email
        )
    }
}

#if DEBUG
extension SessionStore {
    static var previewDeconnecte: SessionStore {
        let session = SessionStore()
        session.restaurationEnCours = false
        return session
    }

    static var previewConnecte: SessionStore {
        let session = SessionStore()
        session.utilisateur = UtilisateurDTO(
            id: UUID(),
            nom: "Martin",
            prenom: "Alex",
            email: "alex.martin@example.test"
        )
        session.restaurationEnCours = false
        return session
    }
}
#endif
