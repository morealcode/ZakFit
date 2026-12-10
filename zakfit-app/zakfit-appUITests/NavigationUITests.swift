//
//  NavigationUITests.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import XCTest

final class NavigationUITests: XCTestCase {
    @MainActor
    func testNavigationEntreLesOngletsPrincipaux() {
        let app = XCUIApplication()
        app.launchArguments.append("-ui-testing")
        app.launch()

        let onglets = [
            "Tableau de bord",
            "Repas",
            "Activités",
            "Profil"
        ]

        for nom in onglets {
            let onglet = app.tabBars.buttons[nom]

            XCTAssertTrue(
                onglet.waitForExistence(timeout: 5),
                "L’onglet « \(nom) » devrait être visible."
            )

            onglet.tap()
            XCTAssertTrue(onglet.isSelected)
        }
    }
}
