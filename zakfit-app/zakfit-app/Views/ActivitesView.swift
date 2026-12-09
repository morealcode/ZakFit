//
//  ActivitesView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

struct ActivitesView: View {
    @State private var viewModel = ActivitesViewModel()

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "figure.walk")
                .font(.largeTitle)

            Text("Activités")
                .font(.title2.bold())

            Text(viewModel.message)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Activités")
    }
}
