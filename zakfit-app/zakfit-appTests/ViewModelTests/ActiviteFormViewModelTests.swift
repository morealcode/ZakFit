//
//  ActiviteFormViewModelTests.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation
import Testing
@testable import zakfit_app

@MainActor
struct ActiviteFormViewModelTests {
    @Test
    func initialiseUneNouvelleActiviteAvecLesValeursParDefaut() {
        let date = Date(timeIntervalSince1970: 0)
        let viewModel = ActiviteFormViewModel(dateInitiale: date)

        #expect(viewModel.type == .cardio)
        #expect(viewModel.dateHeure == date)
        #expect(viewModel.duree.isEmpty)
        #expect(viewModel.calories.isEmpty)
        #expect(!viewModel.estModification)
    }

    @Test(arguments: ["", "abc", "0", "-5"])
    func refuseUneDureeInvalide(_ duree: String) async {
        let viewModel = ActiviteFormViewModel()
        viewModel.duree = duree

        let resultat = await viewModel.enregistrer()

        #expect(!resultat)
        #expect(viewModel.erreur == "La durée doit être un nombre supérieur à zéro.")
        #expect(!viewModel.chargement)
    }

    @Test(arguments: ["abc", "-1"])
    func refuseDesCaloriesInvalides(_ calories: String) async {
        let viewModel = ActiviteFormViewModel()
        viewModel.duree = "30"
        viewModel.calories = calories

        let resultat = await viewModel.enregistrer()

        #expect(!resultat)
        #expect(viewModel.erreur == "Les calories doivent être un nombre positif ou nul.")
        #expect(!viewModel.chargement)
    }
}
