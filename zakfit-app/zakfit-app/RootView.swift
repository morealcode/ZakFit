//
//  RootView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

struct RootView: View {
    @Environment(SessionStore.self) private var session
    @AppStorage("onboardingTermine") private var onboardingTermine = false

    var body: some View {
        Group {
            if session.restaurationEnCours {
                ProgressView("Restauration de la session…")
            } else if session.estConnecte {
                MainTabView()
            } else if !onboardingTermine {
                OnboardingView {
                    onboardingTermine = true
                }
            } else {
                AuthentificationView()
            }
        }
    }
}

#Preview("Déconnecté") {
    RootView()
        .environment(SessionStore.previewDeconnecte)
}

#Preview("Connecté") {
    RootView()
        .environment(SessionStore.previewConnecte)
}
