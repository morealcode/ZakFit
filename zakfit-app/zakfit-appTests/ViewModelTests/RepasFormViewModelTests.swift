//
//  RepasFormViewModelTests.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation
import Testing
@testable import zakfit_app

@MainActor
struct RepasFormViewModelTests {
    @Test
    func commenceAvecUnRepasVide() {
        let date = Date(timeIntervalSince1970: 0)
        let viewModel = RepasFormViewModel(dateInitiale: date)

        #expect(viewModel.type == .dejeuner)
        #expect(viewModel.dateHeure == date)
        #expect(viewModel.lignes.isEmpty)
        #expect(!viewModel.peutEnregistrer)
        #expect(viewModel.nutrition.calories == 0)
    }

    @Test
    func calculeLesValeursNutritionnellesSelonLaQuantite() {
        let viewModel = RepasFormViewModel()
        let aliment = alimentExemple()

        viewModel.ajouter(aliment)
        viewModel.lignes[0].quantite = "150"

        #expect(viewModel.peutEnregistrer)
        #expect(viewModel.nutrition.calories == 300)
        #expect(viewModel.nutrition.proteines == 15)
        #expect(viewModel.nutrition.glucides == 45)
        #expect(viewModel.nutrition.lipides == 7.5)
    }

    @Test
    func accepteUneQuantiteAvecVirgule() {
        let ligne = LigneRepasBrouillon(
            aliment: alimentExemple(),
            quantite: "50,5"
        )

        #expect(ligne.quantiteDecimal == Decimal(string: "50.5"))
        #expect(ligne.calories == 101)
    }

    @Test(arguments: ["", "abc", "0", "-10"])
    func refuseUneQuantiteInvalide(_ quantite: String) {
        let viewModel = RepasFormViewModel()
        viewModel.ajouter(alimentExemple())
        viewModel.lignes[0].quantite = quantite

        #expect(!viewModel.peutEnregistrer)
    }

    @Test
    func retirerSupprimeLaLigneDuRepas() {
        let viewModel = RepasFormViewModel()
        viewModel.ajouter(alimentExemple())
        let ligne = viewModel.lignes[0]

        viewModel.retirer(ligne)

        #expect(viewModel.lignes.isEmpty)
        #expect(!viewModel.peutEnregistrer)
    }

    @Test
    func refuserEnregistrementSansLigneValide() async {
        let viewModel = RepasFormViewModel()

        let resultat = await viewModel.enregistrer()

        #expect(!resultat)
        #expect(viewModel.erreur == "Ajoute au moins un aliment et vérifie les quantités.")
        #expect(!viewModel.chargement)
    }

    private func alimentExemple() -> AlimentDTO {
        AlimentDTO(
            id: UUID(),
            nom: "Aliment test",
            caloriesPour100g: 200,
            proteinesPour100g: 10,
            glucidesPour100g: 30,
            lipidesPour100g: 5
        )
    }
}
