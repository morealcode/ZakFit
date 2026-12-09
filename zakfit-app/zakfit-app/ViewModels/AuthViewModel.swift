//
//  AuthViewModel.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Observation
import Foundation

@MainActor
@Observable
final class AuthViewModel {
    enum Mode {
        case connexion
        case inscription
    }

    var mode: Mode = .connexion
    var nom = ""
    var prenom = ""
    var email = ""
    var motDePasse = ""
    var confirmationMotDePasse = ""
    var chargement = false
    var erreur: String?

    var estEnInscription: Bool {
        mode == .inscription
    }

    func changerMode() {
        mode = estEnInscription ? .connexion : .inscription
        erreur = nil
    }

    func envoyer(avec session: SessionStore) async {
        erreur = nil

        let emailNettoye = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !emailNettoye.isEmpty, !motDePasse.isEmpty else {
            erreur = "Saisis ton email et ton mot de passe."
            return
        }

        if estEnInscription {
            guard !nom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  !prenom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                erreur = "Saisis ton nom et ton prénom."
                return
            }

            guard motDePasse.count >= 8 else {
                erreur = "Le mot de passe doit contenir au moins 8 caractères."
                return
            }

            guard motDePasse == confirmationMotDePasse else {
                erreur = "Les mots de passe ne correspondent pas."
                return
            }
        }

        chargement = true
        defer { chargement = false }

        do {
            if estEnInscription {
                try await session.inscrire(
                    nom: nom,
                    prenom: prenom,
                    email: emailNettoye,
                    motDePasse: motDePasse
                )
            } else {
                try await session.connecter(
                    email: emailNettoye,
                    motDePasse: motDePasse
                )
            }
        } catch {
            erreur = error.localizedDescription
        }
    }
}
