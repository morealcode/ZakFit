//
//  ActivitesViewModelTests.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation
import Testing
@testable import zakfit_app

@MainActor
struct ActivitesViewModelTests {
    @Test
    func calculeLaDureeTotale() {
        let viewModel = ActivitesViewModel(
            previewActivites: [
                activite(duree: 35, calories: 160),
                activite(duree: 30, calories: 250)
            ]
        )

        #expect(viewModel.dureeTotale == 65)
    }

    @Test
    func additionneLesCaloriesEnIgnorantLesValeursAbsentes() {
        let viewModel = ActivitesViewModel(
            previewActivites: [
                activite(duree: 35, calories: 160),
                activite(duree: 30, calories: nil),
                activite(duree: 20, calories: 250)
            ]
        )

        #expect(viewModel.caloriesBrulees == 410)
    }

    @Test
    func supprimeUneActiviteEnModePreview() async {
        let premiere = activite(duree: 35, calories: 160)
        let seconde = activite(duree: 30, calories: 250)
        let viewModel = ActivitesViewModel(
            previewActivites: [premiere, seconde]
        )

        await viewModel.supprimer(premiere)

        #expect(viewModel.activites.map(\.id) == [seconde.id])
        #expect(viewModel.dureeTotale == 30)
    }

    @Test
    func chargerNeRemplacePasLesDonneesPreview() async {
        let activite = activite(duree: 35, calories: 160)
        let viewModel = ActivitesViewModel(previewActivites: [activite])

        await viewModel.charger()

        #expect(viewModel.activites.map(\.id) == [activite.id])
        #expect(!viewModel.chargement)
        #expect(viewModel.erreur == nil)
    }

    @Test
    func formateUneDatePourLApiEnUTC() {
        let date = Date(timeIntervalSince1970: 0)

        #expect(ActivitesViewModel.dateAPI(date) == "1970-01-01")
    }

    private func activite(
        duree: Int,
        calories: Decimal?
    ) -> ActiviteDTO {
        ActiviteDTO(
            id: UUID(),
            type: .marche,
            dateHeure: "2026-12-10T07:30:00Z",
            dureeMinutes: duree,
            caloriesBrulees: calories
        )
    }
}
