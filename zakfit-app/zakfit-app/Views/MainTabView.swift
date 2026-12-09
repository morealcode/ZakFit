//
//  MainTabView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

private enum ZakFitTab: Hashable {
    case tableauDeBord
    case repas
    case activites
    case profil
}

struct MainTabView: View {
    @State private var selection: ZakFitTab = .tableauDeBord

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack {
                TableauDeBordView()
            }
            .tabItem {
                Label("Tableau de bord", systemImage: "chart.bar.xaxis")
            }
            .tag(ZakFitTab.tableauDeBord)

            NavigationStack {
                RepasView()
            }
            .tabItem {
                Label("Repas", systemImage: "fork.knife")
            }
            .tag(ZakFitTab.repas)

            NavigationStack {
                ActivitesView()
            }
            .tabItem {
                Label("Activités", systemImage: "figure.walk")
            }
            .tag(ZakFitTab.activites)

            NavigationStack {
                ProfilView()
            }
            .tabItem {
                Label("Profil", systemImage: "person.crop.circle")
            }
            .tag(ZakFitTab.profil)
        }
    }
}

#Preview {
    MainTabView()
}
