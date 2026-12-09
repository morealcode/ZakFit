//
//  ProfilView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

struct ProfilView: View {
    @Environment(SessionStore.self) private var session
    @State private var viewModel = ProfilViewModel()

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.crop.circle")
                .font(.largeTitle)

            Text("Profil")
                .font(.title2.bold())

            Text(viewModel.message)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Se déconnecter", role: .destructive) {
                session.deconnecter()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Profil")
    }
}
