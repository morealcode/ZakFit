//
//  ObjectifFormViewModelTests.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation
import Testing
@testable import zakfit_app

@MainActor
struct ObjectifFormViewModelTests {
    @Test
    func nouvelObjectifUtiliseLesValeursParDefaut() {
        let viewModel = ObjectifFormViewModel()

        #expect(viewModel.type == .caloriesQuotidiennes)
        #expect(viewModel.unite == .kcalJour)
        #expect(viewModel.valeurCible.isEmpty)
        #expect(viewModel.unitesDisponibles == [.kcalJour])
    }

    @Test
    func objectifCaloriqueProposeUniquementKcalParJour() {
        let viewModel = ObjectifFormViewModel()

        #expect(viewModel.unitesDisponibles == [.kcalJour])
    }

    @Test
    func choisirActiviteSelectionneSeancesParSemaine() {
        let viewModel = ObjectifFormViewModel()

        viewModel.choisir(.activitePhysique)

        #expect(viewModel.type == .activitePhysique)
        #expect(viewModel.unite == .seancesSemaine)
        #expect(
            viewModel.unitesDisponibles ==
            [.seancesSemaine, .minutesSemaine, .kcalSemaine]
        )
    }

    @Test
    func choisirCaloriesRetablitUniteKcalParJour() {
        let viewModel = ObjectifFormViewModel()
        viewModel.choisir(.activitePhysique)

        viewModel.choisir(.caloriesQuotidiennes)

        #expect(viewModel.type == .caloriesQuotidiennes)
        #expect(viewModel.unite == .kcalJour)
    }

    @Test
    func initialiseLeFormulaireDepuisUnObjectifExistant() {
        let objectif = ObjectifDTO(
            id: UUID(),
            type: .activitePhysique,
            valeurCible: 150,
            unite: .minutesSemaine
        )

        let viewModel = ObjectifFormViewModel(objectif: objectif)

        #expect(viewModel.type == .activitePhysique)
        #expect(viewModel.unite == .minutesSemaine)
        #expect(viewModel.valeurCible == "150")
    }

    @Test(arguments: ["", "abc", "0", "-5"])
    func refuseUneValeurCibleInvalide(valeur: String) async {
        let viewModel = ObjectifFormViewModel()
        viewModel.valeurCible = valeur

        let resultat = await viewModel.enregistrer(objectif: nil)

        #expect(!resultat)
        #expect(viewModel.erreur == "Saisis une valeur supérieure à zéro.")
        #expect(!viewModel.chargement)
    }
}
