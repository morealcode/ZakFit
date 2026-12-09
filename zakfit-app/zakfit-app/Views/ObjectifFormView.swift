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

                HStack {
                    typeButton(.caloriesQuotidiennes, titre: "Calories quotidiennes")
                    typeButton(.activitePhysique, titre: "Activité physique")
                }

                Text(viewModel.type == .caloriesQuotidiennes
                     ? "Cible quotidienne (kcal/jour)"
                     : "Type de mesure")
                    .font(.headline)

                if viewModel.type == .activitePhysique {
                    Picker("Unité", selection: $viewModel.unite) {
                        ForEach(viewModel.unitesDisponibles, id: \.self) { unite in
                            Text(uniteLabel(unite)).tag(unite)
                        }
                    }
                    .pickerStyle(.menu)
                }

                TextField("Valeur cible", text: $viewModel.valeurCible)
                    .keyboardType(.decimalPad)
                    .padding()
                    .background(.white, in: RoundedRectangle(cornerRadius: 14))

                if viewModel.type == .activitePhysique {
                    Label(
                        "Cet objectif sera suivi indépendamment de vos autres objectifs.",
                        systemImage: "info.circle"
                    )
                    .font(.subheadline)
                    .padding()
                    .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
                }

                if let erreur = viewModel.erreur {
                    Text(erreur).foregroundStyle(.red)
                }

                Button {
                    Task {
                        if await viewModel.enregistrer(objectif: objectif) {
                            onSave()
                            dismiss()
                        }
                    }
                } label: {
                    if viewModel.chargement {
                        ProgressView().tint(.white)
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Enregistrer")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.orange)

                Button("Annuler et revenir à la liste") {
                    dismiss()
                }
                .buttonStyle(.bordered)
                .tint(Color.orange)
                .frame(maxWidth: .infinity)
            }
            .padding()
        }
        .background(Color(red: 0.98, green: 0.96, blue: 0.94))
        .navigationTitle(objectif == nil ? "Ajouter un objectif" : "Modifier un objectif")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func typeButton(_ type: TypeObjectif, titre: String) -> some View {
        Button {
            viewModel.choisir(type)
        } label: {
            HStack {
                Image(systemName: viewModel.type == type ? "largecircle.fill.circle" : "circle")
                Text(titre)
                    .font(.subheadline.weight(.medium))
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .padding(8)
            .foregroundStyle(viewModel.type == type ? Color.orange : Color.primary)
            .background(
                viewModel.type == type ? Color.orange.opacity(0.16) : Color.white,
                in: RoundedRectangle(cornerRadius: 14)
            )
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
