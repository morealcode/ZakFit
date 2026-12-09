//
//  ProfilViewModel.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class ProfileViewModel {
    private let service = ProfileService()

    var profil: ProfilDTO?
    var prenom = ""
    var nom = ""
    var email = ""
    var taille = ""
    var poids = ""

    var motDePasseActuel = ""
    var nouveauMotDePasse = ""
    var confirmationMotDePasse = ""

    var chargement = false
    var erreur: String?
    var messageSucces: String?
    
    private let utiliseDonneesPreview: Bool

    init(previewProfil: ProfilDTO? = nil) {
        self.profil = previewProfil
        self.prenom = previewProfil?.prenom ?? ""
        self.nom = previewProfil?.nom ?? ""
        self.email = previewProfil?.email ?? ""
        self.taille = previewProfil?.tailleCm.map {
            NSDecimalNumber(decimal: $0).stringValue
        } ?? ""
        self.poids = previewProfil?.poidsKg.map {
            NSDecimalNumber(decimal: $0).stringValue
        } ?? ""
        self.utiliseDonneesPreview = previewProfil != nil
    }

    func load() async {
        
        guard !utiliseDonneesPreview else { return }
        
        chargement = true
        defer { chargement = false }

        do {
            let profil = try await service.load()
            appliquer(profil)
        } catch {
            erreur = error.localizedDescription
        }
    }

    func saveProfile(session: SessionStore) async {
        if utiliseDonneesPreview {
            messageSucces = "Aperçu : aucune modification n’a été envoyée."
            return
        }
        
        guard let profil else { return }
        
        erreur = nil
        messageSucces = nil

        let tailleModifiee = taille != decimalString(profil.tailleCm)
        let poidsModifie = poids != decimalString(profil.poidsKg)

        let input = ModifierProfilRequestDTO(
            nom: nom == profil.nom ? nil : nom.trimmingCharacters(in: .whitespacesAndNewlines),
            prenom: prenom == profil.prenom ? nil : prenom.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email == profil.email ? nil : email.trimmingCharacters(in: .whitespacesAndNewlines),
            tailleCm: tailleModifiee ? decimal(taille) : nil,
            poidsKg: poidsModifie ? decimal(poids) : nil,
            motDePasseActuel: nil,
            nouveauMotDePasse: nil,
            confirmationMotDePasse: nil
        )

        guard input.nom != nil || input.prenom != nil || input.email != nil
                || input.tailleCm != nil || input.poidsKg != nil else {
            erreur = "Aucune information à modifier."
            return
        }

        await update(input, session: session)
    }

    func changePassword(session: SessionStore) async {
        if utiliseDonneesPreview {
            messageSucces = "Aperçu : aucune modification n’a été envoyée."
            return
        }
        
        erreur = nil
        messageSucces = nil

        guard !motDePasseActuel.isEmpty,
              !nouveauMotDePasse.isEmpty,
              !confirmationMotDePasse.isEmpty else {
            erreur = "Remplis les trois champs du mot de passe."
            return
        }

        guard nouveauMotDePasse.count >= 8 else {
            erreur = "Le nouveau mot de passe doit contenir au moins 8 caractères."
            return
        }

        guard nouveauMotDePasse == confirmationMotDePasse else {
            erreur = "Les mots de passe ne correspondent pas."
            return
        }

        let input = ModifierProfilRequestDTO(
            nom: nil,
            prenom: nil,
            email: nil,
            tailleCm: nil,
            poidsKg: nil,
            motDePasseActuel: motDePasseActuel,
            nouveauMotDePasse: nouveauMotDePasse,
            confirmationMotDePasse: confirmationMotDePasse
        )

        await update(input, session: session)

        if erreur == nil {
            motDePasseActuel = ""
            nouveauMotDePasse = ""
            confirmationMotDePasse = ""
            messageSucces = "Mot de passe modifié."
        }
    }

    private func update(
        _ input: ModifierProfilRequestDTO,
        session: SessionStore
    ) async {
        chargement = true
        defer { chargement = false }

        do {
            let profil = try await service.update(input)
            appliquer(profil)
            session.actualiserUtilisateur(profil)
            if messageSucces == nil {
                messageSucces = "Modifications enregistrées."
            }
        } catch {
            erreur = error.localizedDescription
        }
    }

    private func appliquer(_ profil: ProfilDTO) {
        self.profil = profil
        prenom = profil.prenom
        nom = profil.nom
        email = profil.email
        taille = decimalString(profil.tailleCm)
        poids = decimalString(profil.poidsKg)
    }

    private func decimalString(_ value: Decimal?) -> String {
        guard let value else { return "" }
        return NSDecimalNumber(decimal: value).stringValue
    }

    private func decimal(_ value: String) -> Decimal? {
        let normalized = value.replacingOccurrences(of: ",", with: ".")
        return Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX"))
    }
}
