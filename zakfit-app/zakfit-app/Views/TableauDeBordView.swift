//
//  TableauDeBordView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

struct TableauDeBordView: View {
    @State private var viewModel = TableauDeBordViewModel()

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.xaxis")
                .font(.largeTitle)

            Text("Tableau de bord")
                .font(.title2.bold())

            Text(viewModel.message)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Tableau de bord")
    }
}
