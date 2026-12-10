//
//  RepasViewModelTests.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation
import Testing
@testable import zakfit_app

@MainActor
struct RepasViewModelTests {
    @Test
    func calculeLesTotauxNutritionnelsJournaliers() {
        let viewModel = RepasViewModel(
            previewRepas: [
                repas(calories: 420, proteines: 20, glucides: 55, lipides: 12),
                repas(calories: 710, proteines: 48, glucides: 70, lipides: 25)
            ]
        )

        #expect(viewModel.totalJournalier.calories == 1130)
        #expect(viewModel.totalJournalier.proteines == 68)
        #expect(viewModel.totalJournalier.glucides == 125)
        #expect(viewModel.totalJournalier.lipides == 37)
    }

    @Test
    func totauxNutritionnelsSontNulsSansRepas() {
        let viewModel = RepasViewModel(previewRepas: [])

        #expect(viewModel.totalJournalier.calories == 0)
        #expect(viewModel.totalJournalier.proteines == 0)
        #expect(viewModel.totalJournalier.glucides == 0)
        #expect(viewModel.totalJournalier.lipides == 0)
    }

    @Test
    func supprimeUnRepasEnModePreview() async {
        let premierRepas = repas(calories: 420, proteines: 20, glucides: 55, lipides: 12)
        let secondRepas = repas(calories: 710, proteines: 48, glucides: 70, lipides: 25)
        let viewModel = RepasViewModel(previewRepas: [premierRepas, secondRepas])

        await viewModel.supprimer(premierRepas)

        #expect(viewModel.repas.map(\.id) == [secondRepas.id])
        #expect(viewModel.totalJournalier.calories == 710)
    }

    @Test
    func chargerConserveLesDonneesPreview() async {
        let repasPreview = repas(calories: 420, proteines: 20, glucides: 55, lipides: 12)
        let viewModel = RepasViewModel(previewRepas: [repasPreview])

        await viewModel.charger()

        #expect(viewModel.repas.map(\.id) == [repasPreview.id])
        #expect(!viewModel.chargement)
        #expect(viewModel.erreur == nil)
    }

    @Test
    func formateUneDatePourLApiEnUTC() {
        let date = Date(timeIntervalSince1970: 0)

        #expect(RepasViewModel.dateAPI(date) == "1970-01-01")
    }

    private func repas(
        calories: Decimal,
        proteines: Decimal,
        glucides: Decimal,
        lipides: Decimal
    ) -> RepasDTO {
        RepasDTO(
            id: UUID(),
            dateHeure: "2026-12-10T12:00:00Z",
            type: .dejeuner,
            lignes: [],
            nutrition: NutritionRepasDTO(
                calories: calories,
                proteines: proteines,
                glucides: glucides,
                lipides: lipides
            )
        )
    }
}
