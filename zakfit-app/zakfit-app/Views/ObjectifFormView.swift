//
//  ObjectifFormView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

struct ObjectifFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ObjectifFormViewModel

    let objectif: ObjectifDTO?
    let onSave: () -> Void

    init(objectif: ObjectifDTO?, onSave: @escaping () -> Void) {
        self.objectif = objectif
        self.onSave = onSave
        _viewModel = State(
            initialValue: ObjectifFormViewModel(objectif: objectif)
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Type d’objectif")
                    .font(.headline)

                HStack(spacing: 12) {
                    typeButton(.caloriesQuotidiennes, titre: "Calories quotidiennes")
                    typeButton(.activitePhysique, titre: "Activité physique")
                }

                Text(
                    viewModel.type == .caloriesQuotidiennes
                        ? "Cible quotidienne (kcal/jour)"
                        : "Type de mesure"
                )
                .font(.headline)

                if viewModel.type == .activitePhysique {
                    Picker("Unité", selection: $viewModel.unite) {
                        ForEach(viewModel.unitesDisponibles, id: \.self) { unite in
                            Text(uniteLabel(unite)).tag(unite)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(ZakFitColors.accent)
                    .padding(.horizontal, 14)
                    .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                    .background(.white, in: RoundedRectangle(cornerRadius: 14))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(ZakFitColors.fieldBorder, lineWidth: 1)
                    }
                }

                TextField("Valeur cible", text: $viewModel.valeurCible)
                    .keyboardType(.decimalPad)
                    .padding()
                    .background(.white, in: RoundedRectangle(cornerRadius: 14))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(ZakFitColors.fieldBorder, lineWidth: 1)
                    }

                if viewModel.type == .activitePhysique {
                    Label(
                        "Cet objectif sera suivi indépendamment de vos autres objectifs.",
                        systemImage: "info.circle"
                    )
                    .font(.subheadline)
                    .foregroundStyle(ZakFitColors.secondaryText)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        ZakFitColors.peach.opacity(0.35),
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                }

                if let erreur = viewModel.erreur {
                    Text(erreur)
                        .foregroundStyle(.red)
                }

                Button {
                    Task {
                        if await viewModel.enregistrer(objectif: objectif) {
                            onSave()
                            dismiss()
                        }
                    }
                } label: {
                    Group {
                        if viewModel.chargement {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Enregistrer")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 54)
                }
                .foregroundStyle(.white)
                .background(
                    ZakFitColors.accent,
                    in: RoundedRectangle(cornerRadius: 16)
                )
                .disabled(viewModel.chargement)

                Button("Annuler et revenir à la liste") {
                    dismiss()
                }
                .fontWeight(.semibold)
                .foregroundStyle(ZakFitColors.accent)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(
                    ZakFitColors.peach,
                    in: RoundedRectangle(cornerRadius: 16)
                )
            }
            .padding()
        }
        .background(ZakFitColors.background.ignoresSafeArea())
        .navigationTitle(objectif == nil ? "Ajouter un objectif" : "Modifier un objectif")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func typeButton(_ type: TypeObjectif, titre: String) -> some View {
        let selectionne = viewModel.type == type

        return Button {
            viewModel.choisir(type)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: selectionne ? "largecircle.fill.circle" : "circle")
                Text(titre)
                    .font(.subheadline.weight(.medium))
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .padding(8)
            .foregroundStyle(selectionne ? ZakFitColors.accent : Color.primary)
            .background(
                selectionne ? ZakFitColors.peach : .white,
                in: RoundedRectangle(cornerRadius: 14)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        selectionne ? ZakFitColors.accent.opacity(0.5) : ZakFitColors.fieldBorder,
                        lineWidth: 1
                    )
            }
        }
        .buttonStyle(.plain)
    }

    private func uniteLabel(_ unite: UniteObjectif) -> String {
        switch unite {
        case .kcalJour: "kcal/jour"
        case .minutesSemaine: "minutes/semaine"
        case .seancesSemaine: "séances/semaine"
        case .kcalSemaine: "kcal/semaine"
        }
    }
}
