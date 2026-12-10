//
//  ActiviteFormView.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import SwiftUI

struct ActiviteFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ActiviteFormViewModel

    let onSave: () -> Void

    private let colonnes = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    init(
        activite: ActiviteDTO? = nil,
        dateInitiale: Date = Date(),
        onSave: @escaping () -> Void
    ) {
        self.onSave = onSave
        _viewModel = State(
            initialValue: ActiviteFormViewModel(
                activite: activite,
                dateInitiale: dateInitiale
            )
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Type d’activité")
                    .font(.subheadline.weight(.semibold))

                LazyVGrid(columns: colonnes, spacing: 10) {
                    ForEach(TypeActivite.allCases, id: \.self) { type in
                        boutonType(type)
                    }
                }

                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Date")
                            .font(.subheadline.weight(.semibold))

                        DatePicker(
                            "Date",
                            selection: $viewModel.dateHeure,
                            displayedComponents: .date
                        )
                        .labelsHidden()
                        .tint(ZakFitColors.accent)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Heure")
                            .font(.subheadline.weight(.semibold))

                        DatePicker(
                            "Heure",
                            selection: $viewModel.dateHeure,
                            displayedComponents: .hourAndMinute
                        )
                        .labelsHidden()
                        .tint(ZakFitColors.accent)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                champ(
                    "Durée (minutes)",
                    texte: $viewModel.duree,
                    exemple: "Ex. 45",
                    clavier: .numberPad
                )

                champ(
                    "Calories brûlées (facultatif)",
                    texte: $viewModel.calories,
                    exemple: "Ex. 300",
                    clavier: .decimalPad
                )

                Label(
                    "Vous pouvez laisser les calories vides si vous ne les connaissez pas.",
                    systemImage: "info.circle"
                )
                .font(.subheadline)
                .foregroundStyle(ZakFitColors.secondaryText)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ZakFitColors.peach.opacity(0.45), in: RoundedRectangle(cornerRadius: 14))

                if let erreur = viewModel.erreur {
                    Text(erreur)
                        .foregroundStyle(.red)
                        .font(.subheadline)
                }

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
                            Text(
                                viewModel.estModification
                                    ? "Enregistrer les modifications"
                                    : "Enregistrer l’activité"
                            )
                            .fontWeight(.semibold)
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(ZakFitColors.accent, in: RoundedRectangle(cornerRadius: 16))
                }
                .disabled(viewModel.chargement)
            }
            .padding()
        }
        .background(ZakFitColors.background.ignoresSafeArea())
        .navigationTitle(viewModel.estModification ? "Modifier l’activité" : "Ajouter une activité")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func boutonType(_ type: TypeActivite) -> some View {
        let selectionne = viewModel.type == type

        return Button {
            viewModel.type = type
        } label: {
            HStack(spacing: 9) {
                Image(systemName: selectionne ? "largecircle.fill.circle" : "circle")
                Text(type.titre)
                    .font(.subheadline.weight(.medium))
                Spacer(minLength: 0)
            }
            .foregroundStyle(selectionne ? ZakFitColors.accent : Color.primary)
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(
                selectionne ? ZakFitColors.peach : .white,
                in: RoundedRectangle(cornerRadius: 14)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        selectionne ? ZakFitColors.accent.opacity(0.6) : ZakFitColors.fieldBorder,
                        lineWidth: 1
                    )
            }
        }
        .buttonStyle(.plain)
    }

    private func champ(
        _ titre: String,
        texte: Binding<String>,
        exemple: String,
        clavier: UIKeyboardType
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titre)
                .font(.subheadline.weight(.semibold))

            TextField(exemple, text: texte)
                .keyboardType(clavier)
                .padding(.horizontal, 14)
                .frame(minHeight: 54)
                .background(.white, in: RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(ZakFitColors.fieldBorder, lineWidth: 1)
                }
        }
    }
}

#Preview("Ajouter une activité") {
    NavigationStack {
        ActiviteFormView(dateInitiale: .now, onSave: {})
    }
}
