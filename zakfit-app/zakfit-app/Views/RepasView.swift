//
//  RepasView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

struct RepasView: View {
    @State private var viewModel: RepasViewModel
    @State private var repasASupprimer: RepasDTO?

    init(previewRepas: [RepasDTO]? = nil) {
        _viewModel = State(
            initialValue: RepasViewModel(previewRepas: previewRepas)
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Repas")
                        .font(.largeTitle.bold())

                    Text("Suivi nutritionnel journalier")
                        .font(.title3)
                        .foregroundStyle(ZakFitColors.secondaryText)
                }

                DatePicker(
                    "Date consultée",
                    selection: $viewModel.date,
                    displayedComponents: .date
                )
                .datePickerStyle(.compact)
                .padding()
                .background(.white, in: RoundedRectangle(cornerRadius: 18))

                carteTotal

                if let erreur = viewModel.erreur {
                    Text(erreur).foregroundStyle(.red)
                }

                if viewModel.chargement {
                    ProgressView().frame(maxWidth: .infinity)
                }

                if viewModel.repas.isEmpty && !viewModel.chargement {
                    ContentUnavailableView(
                        "Aucun repas",
                        systemImage: "fork.knife",
                        description: Text("Ajoute un repas pour suivre ta nutrition.")
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                }

                ForEach(viewModel.repas) { repas in
                    RepasCardView(repas: repas)
                        .contextMenu {
                            Button("Supprimer", role: .destructive) {
                                repasASupprimer = repas
                            }
                        }
                }
            }
            .padding()
        }
        .background(ZakFitColors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            NavigationLink {
                RepasFormView(dateInitiale: viewModel.date) {
                    Task { await viewModel.charger() }
                }
            } label: {
                Label("Ajouter un repas", systemImage: "plus")
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22)
                    .frame(height: 54)
                    .background(ZakFitColors.accent, in: Capsule())
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
            }
            .padding(.bottom, 8)
        }
        .onChange(of: viewModel.date) { _, _ in
            Task { await viewModel.charger() }
        }
        .confirmationDialog(
            "Supprimer ce repas ?",
            isPresented: Binding(
                get: { repasASupprimer != nil },
                set: { if !$0 { repasASupprimer = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Supprimer", role: .destructive) {
                guard let repasASupprimer else { return }
                Task { await viewModel.supprimer(repasASupprimer) }
            }
        }
        .task {
            await viewModel.charger()
        }
    }

    private var carteTotal: some View {
        let total = viewModel.totalJournalier

        return VStack(alignment: .leading, spacing: 16) {
            Text("Total journalier")
                .font(.headline)
                .foregroundStyle(ZakFitColors.accent)

            Text("\(format(total.calories, decimales: 0)) kcal")
                .font(.largeTitle.bold())

            Divider()

            HStack {
                macro("Protéines", total.proteines)
                Spacer()
                macro("Glucides", total.glucides)
                Spacer()
                macro("Lipides", total.lipides)
            }
        }
        .padding(20)
        .background(ZakFitColors.peach, in: RoundedRectangle(cornerRadius: 22))
    }

    private func macro(_ titre: String, _ valeur: Decimal) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("\(format(valeur, decimales: 0)) g")
                .font(.headline)
            Text(titre)
                .font(.caption)
                .foregroundStyle(ZakFitColors.secondaryText)
        }
    }
}

private struct RepasCardView: View {
    let repas: RepasDTO

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(repas.type.titre)
                    .font(.headline)

                Spacer()

                Text("\(format(repas.nutrition.calories, decimales: 0)) kcal")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ZakFitColors.accent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(ZakFitColors.peach, in: Capsule())
            }

            ForEach(Array(repas.lignes.enumerated()), id: \.offset) { _, ligne in
                HStack {
                    Text(ligne.aliment.nom)
                        .foregroundStyle(ZakFitColors.secondaryText)

                    Spacer()

                    Text("\(format(ligne.quantiteGrammes, decimales: 0)) g")
                        .foregroundStyle(ZakFitColors.secondaryText)
                        .frame(width: 60, alignment: .trailing)

                    Text("\(format(ligne.calories, decimales: 0)) kcal")
                        .fontWeight(.semibold)
                        .frame(width: 78, alignment: .trailing)
                }
                .font(.subheadline)
            }
        }
        .padding(18)
        .background(.white, in: RoundedRectangle(cornerRadius: 20))
    }
}

private func format(_ valeur: Decimal, decimales: Int) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = decimales
    formatter.minimumFractionDigits = 0
    formatter.groupingSeparator = " "
    return formatter.string(from: NSDecimalNumber(decimal: valeur)) ?? "0"
}

#Preview("Suivi des repas") {
    let avoine = AlimentDTO(
        id: UUID(),
        nom: "Flocons d’avoine",
        caloriesPour100g: 380,
        proteinesPour100g: 13,
        glucidesPour100g: 68,
        lipidesPour100g: 7
    )

    let banane = AlimentDTO(
        id: UUID(),
        nom: "Banane",
        caloriesPour100g: 89,
        proteinesPour100g: 1.1,
        glucidesPour100g: 22.8,
        lipidesPour100g: 0.3
    )

    let yaourt = AlimentDTO(
        id: UUID(),
        nom: "Yaourt nature",
        caloriesPour100g: 63,
        proteinesPour100g: 4.5,
        glucidesPour100g: 5.2,
        lipidesPour100g: 3.5
    )

    let petitDejeuner = RepasDTO(
        id: UUID(),
        dateHeure: "2026-12-09T08:00:00Z",
        type: .petitDejeuner,
        lignes: [
            LigneRepasDTO(aliment: avoine, quantiteGrammes: 60),
            LigneRepasDTO(aliment: banane, quantiteGrammes: 120),
            LigneRepasDTO(aliment: yaourt, quantiteGrammes: 135)
        ],
        nutrition: NutritionRepasDTO(
            calories: 420,
            proteines: 18,
            glucides: 65,
            lipides: 11
        )
    )

    let poulet = AlimentDTO(
        id: UUID(),
        nom: "Blanc de poulet",
        caloriesPour100g: 165,
        proteinesPour100g: 31,
        glucidesPour100g: 0,
        lipidesPour100g: 3.6
    )

    let riz = AlimentDTO(
        id: UUID(),
        nom: "Riz basmati cuit",
        caloriesPour100g: 121,
        proteinesPour100g: 2.7,
        glucidesPour100g: 25.2,
        lipidesPour100g: 0.3
    )

    let legumes = AlimentDTO(
        id: UUID(),
        nom: "Légumes verts",
        caloriesPour100g: 36,
        proteinesPour100g: 2,
        glucidesPour100g: 7,
        lipidesPour100g: 0.2
    )

    let huile = AlimentDTO(
        id: UUID(),
        nom: "Huile d’olive",
        caloriesPour100g: 870,
        proteinesPour100g: 0,
        glucidesPour100g: 0,
        lipidesPour100g: 100
    )

    let dejeuner = RepasDTO(
        id: UUID(),
        dateHeure: "2026-12-09T12:30:00Z",
        type: .dejeuner,
        lignes: [
            LigneRepasDTO(aliment: poulet, quantiteGrammes: 150),
            LigneRepasDTO(aliment: riz, quantiteGrammes: 250),
            LigneRepasDTO(aliment: legumes, quantiteGrammes: 200),
            LigneRepasDTO(aliment: huile, quantiteGrammes: 10)
        ],
        nutrition: NutritionRepasDTO(
            calories: 710,
            proteines: 55,
            glucides: 75,
            lipides: 18
        )
    )

    let omelette = AlimentDTO(
        id: UUID(),
        nom: "Omelette",
        caloriesPour100g: 105,
        proteinesPour100g: 12.5,
        glucidesPour100g: 1,
        lipidesPour100g: 7
    )

    let salade = AlimentDTO(
        id: UUID(),
        nom: "Salade verte",
        caloriesPour100g: 44,
        proteinesPour100g: 2,
        glucidesPour100g: 8,
        lipidesPour100g: 0.5
    )

    let diner = RepasDTO(
        id: UUID(),
        dateHeure: "2026-12-09T19:30:00Z",
        type: .diner,
        lignes: [
            LigneRepasDTO(aliment: omelette, quantiteGrammes: 200),
            LigneRepasDTO(aliment: salade, quantiteGrammes: 180)
        ],
        nutrition: NutritionRepasDTO(
            calories: 290,
            proteines: 25,
            glucides: 14,
            lipides: 20
        )
    )

    NavigationStack {
        RepasView(previewRepas: [petitDejeuner, dejeuner, diner])
    }
}
