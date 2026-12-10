//
//  ProfileViewModelTests.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation
import Testing
@testable import zakfit_app

@MainActor
struct ProfileViewModelTests {
    @Test
    func initialiseLesChampsDepuisLeProfilPreview() {
        let viewModel = ProfileViewModel(previewProfil: profilExemple())

        #expect(viewModel.prenom == "Zak")
        #expect(viewModel.nom == "Martin")
        #expect(viewModel.email == "zak@example.test")
        #expect(viewModel.taille == "178")
        #expect(viewModel.poids == "74")
    }

    @Test
    func loadNeDeclenchePasDeRequeteEnModePreview() async {
        let viewModel = ProfileViewModel(previewProfil: profilExemple())

        await viewModel.load()

        #expect(viewModel.profil?.email == "zak@example.test")
        #expect(!viewModel.chargement)
        #expect(viewModel.erreur == nil)
    }

    @Test
    func sauvegardePreviewAfficheUnMessageSansEnvoyerDeModification() async {
        let viewModel = ProfileViewModel(previewProfil: profilExemple())
        let session = SessionStore()

        await viewModel.saveProfile(session: session)

        #expect(viewModel.messageSucces == "Aperçu : aucune modification n’a été envoyée.")
        #expect(viewModel.erreur == nil)
    }

    @Test
    func changementDeMotDePassePreviewNeFaitPasDAppelReseau() async {
        let viewModel = ProfileViewModel(previewProfil: profilExemple())
        let session = SessionStore()

        await viewModel.changePassword(session: session)

        #expect(viewModel.messageSucces == "Aperçu : aucune modification n’a été envoyée.")
        #expect(viewModel.erreur == nil)
    }

    @Test
    func refuseUnProfilSansModification() async {
        let viewModel = ProfileViewModel()
        viewModel.profil = profilExemple()
        viewModel.prenom = "Zak"
        viewModel.nom = "Martin"
        viewModel.email = "zak@example.test"
        viewModel.taille = "178"
        viewModel.poids = "74"

        await viewModel.saveProfile(session: SessionStore())

        #expect(viewModel.erreur == "Aucune information à modifier.")
        #expect(!viewModel.chargement)
    }

    @Test
    func refuseUnMotDePasseIncomplet() async {
        let viewModel = ProfileViewModel()

        await viewModel.changePassword(session: SessionStore())

        #expect(viewModel.erreur == "Remplis les trois champs du mot de passe.")
        #expect(!viewModel.chargement)
    }

    @Test
    func refuseUnNouveauMotDePasseTropCourt() async {
        let viewModel = ProfileViewModel()
        viewModel.motDePasseActuel = "ancien"
        viewModel.nouveauMotDePasse = "court"
        viewModel.confirmationMotDePasse = "court"

        await viewModel.changePassword(session: SessionStore())

        #expect(
            viewModel.erreur ==
            "Le nouveau mot de passe doit contenir au moins 8 caractères."
        )
    }

    @Test
    func refuseDesMotsDePasseDifferents() async {
        let viewModel = ProfileViewModel()
        viewModel.motDePasseActuel = "ancien"
        viewModel.nouveauMotDePasse = "nouveaumotdepasse"
        viewModel.confirmationMotDePasse = "autremotdepasse"

        await viewModel.changePassword(session: SessionStore())

        #expect(viewModel.erreur == "Les mots de passe ne correspondent pas.")
    }

    private func profilExemple() -> ProfilDTO {
        ProfilDTO(
            id: UUID(),
            nom: "Martin",
            prenom: "Zak",
            email: "zak@example.test",
            tailleCm: 178,
            poidsKg: 74
        )
    }
}
