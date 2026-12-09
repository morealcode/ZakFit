//
//  RepasFormView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

struct RepasFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: RepasFormViewModel
    @State private var afficherRecherche = false

    let onSave: () -> Void

    init(
        repas: RepasDTO? = nil,
        dateInitiale: Date = Date(),
        onSave: @escaping () -> Void
    ) {
        self.onSave = onSave
        _viewModel = State(
            initialValue: RepasFormViewModel(
                repas: repas,
                dateInitiale: dateInitiale
            )
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Type de repas")
                        .font(.subheadline.weight(.semibold))

                    Picker("Type de repas", selection: $viewModel.type) {
                        ForEach(TypeRepas.allCases, id: \.self) { type in
                            Text(type.titre).tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white, in: RoundedRectangle(cornerRadius: 14))
                }

                HStack(spacing: 12) {
                    DatePicker(
                        "Date",
                        selection: $viewModel.dateHeure,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                    .frame(maxWidth: .infinity)

                    DatePicker(
                        "Heure",
                        selection: $viewModel.dateHeure,
                        displayedComponents: .hourAndMinute
                    )
                    .datePickerStyle(.compact)
                    .frame(maxWidth: .infinity)
                }

                composition

                resumeNutritionnel

                /*if let erreur = viewModel.erreur {
                    Text(erreur).foregroundStyle(.red)
                }*/

                Button {
                    Task {
                        if await viewModel.enregistrer() {
                            onSave()
                            dismiss()
                        }
                    }
                } label: {
                    HStack {
                        if viewModel.chargement {
                            ProgressView().tint(.white)
                        } else {
                            Text("Enregistrer le repas")
                                .fontWeight(.semibold)
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(
                        viewModel.peutEnregistrer
                            ? ZakFitColors.accent
                            : ZakFitColors.accent.opacity(0.45),
                        in: RoundedRectangle(cornerRadius: 16)
                    )
                }
                .disabled(!viewModel.peutEnregistrer || viewModel.chargement)
            }
            .padding()
        }
        .background(ZakFitColors.background.ignoresSafeArea())
        .navigationTitle(viewModel.repasExistant == nil ? "Ajouter un repas" : "Modifier un repas")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $afficherRecherche) {
            rechercheAliments
        }
    }

    private var composition: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("COMPOSITION")
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(ZakFitColors.accent)

            Text("Aliments")
                .font(.title3.bold())

            if viewModel.lignes.isEmpty {
                ContentUnavailableView(
                    "Aucun aliment dans ce repas.",
                    systemImage: "magnifyingglass",
                    description: Text("Recherchez un aliment pour commencer.")
                )
                .frame(minHeight: 120)
            } else {
                ForEach($viewModel.lignes) { $ligne in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(ligne.aliment.nom)
                                .font(.subheadline.weight(.medium))

                            Text("\(format(ligne.aliment.caloriesPour100g, decimales: 0)) kcal / 100 g")
                                .font(.caption)
                                .foregroundStyle(ZakFitColors.secondaryText)
                        }

                        Spacer()

                        TextField("g", text: $ligne.quantite)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 72)
                            .padding(10)
                            .background(
                                ZakFitColors.background,
                                in: RoundedRectangle(cornerRadius: 10)
                            )

                        Button(role: .destructive) {
                            viewModel.retirer(ligne)
                        } label: {
                            Image(systemName: "minus.circle")
                        }
                    }
                }
            }

            Button {
                afficherRecherche = true
            } label: {
                Label("Rechercher un aliment", systemImage: "magnifyingglass")
                    .fontWeight(.semibold)
                    .foregroundStyle(ZakFitColors.accent)
                    .padding(.horizontal, 18)
                    .frame(minHeight: 52)
                    .background(ZakFitColors.peach, in: RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(18)
        .background(.white, in: RoundedRectangle(cornerRadius: 22))
    }

    private var resumeNutritionnel: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Résumé nutritionnel")
                .font(.headline)

            let nutrition = viewModel.nutrition

            HStack {
                miniRésumé("kcal", nutrition.calories)
                miniRésumé("Prot.", nutrition.proteines, suffixe: " g")
                miniRésumé("Gluc.", nutrition.glucides, suffixe: " g")
                miniRésumé("Lip.", nutrition.lipides, suffixe: " g")
            }
        }
        .padding(18)
        .background(.white, in: RoundedRectangle(cornerRadius: 22))
    }

    private var rechercheAliments: some View {
        NavigationStack {
            List {
                TextField("Rechercher un aliment", text: $viewModel.recherche)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                ForEach(viewModel.alimentsTrouves) { aliment in
                    Button {
                        viewModel.ajouter(aliment)
                        afficherRecherche = false
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(aliment.nom)
                                .foregroundStyle(.primary)
                            Text("\(format(aliment.caloriesPour100g, decimales: 0)) kcal / 100 g")
                                .font(.caption)
                                .foregroundStyle(ZakFitColors.secondaryText)
                        }
                    }
                }
            }
            .navigationTitle("Rechercher un aliment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fermer") {
                        afficherRecherche = false
                    }
                }
            }
            .task(id: viewModel.recherche) {
                try? await Task.sleep(for: .milliseconds(300))
                await viewModel.rechercherAliments()
            }
        }
    }

    private func miniRésumé(
        _ titre: String,
        _ valeur: Decimal,
        suffixe: String = ""
    ) -> some View {
        VStack(spacing: 4) {
            Text("\(format(valeur, decimales: 0))\(suffixe)")
                .font(.subheadline.bold())
            Text(titre)
                .font(.caption2)
                .foregroundStyle(ZakFitColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(ZakFitColors.background, in: RoundedRectangle(cornerRadius: 12))
    }
}

private func format(_ valeur: Decimal, decimales: Int) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = decimales
    formatter.groupingSeparator = " "
    return formatter.string(from: NSDecimalNumber(decimal: valeur)) ?? "0"
}
