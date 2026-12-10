//
//  AuthViewModelTests.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Testing
@testable import zakfit_app

@MainActor
struct AuthViewModelTests {
    @Test
    func demarreEnModeConnexion() {
        let viewModel = AuthViewModel()

        #expect(!viewModel.estEnInscription)
        #expect(viewModel.erreur == nil)
    }

    @Test
    func changerModePasseEnInscriptionEtEffaceErreur() {
        let viewModel = AuthViewModel()
        viewModel.erreur = "Ancienne erreur"

        viewModel.changerMode()

        #expect(viewModel.estEnInscription)
        #expect(viewModel.erreur == nil)
    }

    @Test
    func connexionRefuseLesIdentifiantsVides() async {
        let viewModel = AuthViewModel()
        let session = SessionStore()

        await viewModel.envoyer(avec: session)

        #expect(viewModel.erreur == "Saisis ton email et ton mot de passe.")
        #expect(!viewModel.chargement)
    }

    @Test
    func inscriptionRefuseUnNomOuPrenomVide() async {
        let viewModel = AuthViewModel()
        let session = SessionStore()

        viewModel.changerMode()
        viewModel.email = "zak@example.test"
        viewModel.motDePasse = "motdepasse"
        viewModel.confirmationMotDePasse = "motdepasse"
        viewModel.prenom = "Zak"

        await viewModel.envoyer(avec: session)

        #expect(viewModel.erreur == "Saisis ton nom et ton prénom.")
    }

    @Test
    func inscriptionRefuseUnMotDePasseTropCourt() async {
        let viewModel = AuthViewModel()
        let session = SessionStore()

        viewModel.changerMode()
        viewModel.nom = "Martin"
        viewModel.prenom = "Zak"
        viewModel.email = "zak@example.test"
        viewModel.motDePasse = "court"
        viewModel.confirmationMotDePasse = "court"

        await viewModel.envoyer(avec: session)

        #expect(
            viewModel.erreur ==
            "Le mot de passe doit contenir au moins 8 caractères."
        )
    }

    @Test
    func inscriptionRefuseDesMotsDePasseDifferents() async {
        let viewModel = AuthViewModel()
        let session = SessionStore()

        viewModel.changerMode()
        viewModel.nom = "Martin"
        viewModel.prenom = "Zak"
        viewModel.email = "zak@example.test"
        viewModel.motDePasse = "motdepasse"
        viewModel.confirmationMotDePasse = "autremotdepasse"

        await viewModel.envoyer(avec: session)

        #expect(viewModel.erreur == "Les mots de passe ne correspondent pas.")
    }
}
