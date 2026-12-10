//
//  ObjectifsViewModelTests.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation
import Testing
@testable import zakfit_app

@MainActor
struct ObjectifsViewModelTests {
    @Test
    func conserveLesObjectifsEtLaProgressionPreviewAuChargement() async {
        let objectif = ObjectifDTO(
            id: UUID(),
            type: .activitePhysique,
            valeurCible: 4,
            unite: .seancesSemaine
        )
        let avancement = AvancementObjectifDTO(
            id: objectif.id,
            type: .activitePhysique,
            unite: .seancesSemaine,
            valeurCible: 4,
            valeurActuelle: 2,
            pourcentage: 50,
            atteint: false
        )
        let viewModel = ObjectifsViewModel(
            previewObjectifs: [objectif],
            previewProgression: [avancement]
        )

        await viewModel.load()

        #expect(viewModel.objectifs.map(\.id) == [objectif.id])
        #expect(viewModel.progression[objectif.id]?.pourcentage == 50)
        #expect(!viewModel.chargement)
        #expect(viewModel.erreur == nil)
    }

    @Test
    func supprimeUnObjectifDuModePreview() async {
        let objectif = ObjectifDTO(
            id: UUID(),
            type: .caloriesQuotidiennes,
            valeurCible: 2000,
            unite: .kcalJour
        )
        let avancement = AvancementObjectifDTO(
            id: objectif.id,
            type: .caloriesQuotidiennes,
            unite: .kcalJour,
            valeurCible: 2000,
            valeurActuelle: 1200,
            pourcentage: 60,
            atteint: false
        )
        let viewModel = ObjectifsViewModel(
            previewObjectifs: [objectif],
            previewProgression: [avancement]
        )

        await viewModel.delete(objectif)

        #expect(viewModel.objectifs.isEmpty)
        #expect(viewModel.progression[objectif.id] == nil)
    }

    @Test
    func formateLaDateDuJourPourLApi() {
        let composants = ObjectifsViewModel.todayString().split(separator: "-")

        #expect(composants.count == 3)
        #expect(composants[0].count == 4)
        #expect(composants[1].count == 2)
        #expect(composants[2].count == 2)
    }
}
