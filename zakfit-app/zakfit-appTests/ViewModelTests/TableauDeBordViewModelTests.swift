//
//  TableauDeBordViewModelTests.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation
import Testing
@testable import zakfit_app

@MainActor
struct TableauDeBordViewModelTests {
    @Test
    func afficheLePourcentageDeProgression() {
        let viewModel = TableauDeBordViewModel(previewDonnees: donneesPreview())
        let objectif = objectif(pourcentage: 63)

        #expect(viewModel.pourcentageAffiche(objectif) == 63)
    }

    @Test
    func limiteLePourcentageEntreZeroEtCent() {
        let viewModel = TableauDeBordViewModel(previewDonnees: donneesPreview())

        #expect(viewModel.pourcentageAffiche(objectif(pourcentage: 130)) == 100)
        #expect(viewModel.pourcentageAffiche(objectif(pourcentage: -5)) == 0)
    }

    @Test
    func formateLaProgressionAvecSonUnite() {
        let viewModel = TableauDeBordViewModel(previewDonnees: donneesPreview())
        let objectif = AvancementObjectifDTO(
            id: UUID(),
            type: .caloriesQuotidiennes,
            unite: .kcalJour,
            valeurCible: 2000,
            valeurActuelle: 1420,
            pourcentage: 71,
            atteint: false
        )

        #expect(viewModel.progressionAffichee(objectif) == "1420 / 2000 kcal")
    }

    @Test
    func chargerConserveLesDonneesPreview() async {
        let donnees = donneesPreview()
        let viewModel = TableauDeBordViewModel(previewDonnees: donnees)

        await viewModel.charger()

        #expect(viewModel.donnees?.date == donnees.date)
        #expect(viewModel.donnees?.activite.nombreSeances == 2)
        #expect(!viewModel.estEnChargement)
        #expect(viewModel.messageErreur == nil)
    }

    private func objectif(pourcentage: Double) -> AvancementObjectifDTO {
        AvancementObjectifDTO(
            id: UUID(),
            type: .activitePhysique,
            unite: .minutesSemaine,
            valeurCible: 150,
            valeurActuelle: 95,
            pourcentage: pourcentage,
            atteint: false
        )
    }

    private func donneesPreview() -> TableauDeBordDTO {
        TableauDeBordDTO(
            date: "2026-12-10",
            nutrition: NutritionJournaliereDTO(
                calories: 1420,
                proteines: 98,
                glucides: 154,
                lipides: 49
            ),
            activite: ResumeActiviteDTO(
                nombreSeances: 2,
                dureeTotaleMinutes: 65,
                caloriesBrulees: 410
            ),
            objectifs: [objectif(pourcentage: 63)]
        )
    }
}
