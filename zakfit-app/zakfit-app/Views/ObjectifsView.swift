//
//  ObjectifsView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

struct ObjectifsView: View {
    @State private var viewModel: ObjectifsViewModel

    init(
        previewObjectifs: [ObjectifDTO]? = nil,
        previewProgression: [AvancementObjectifDTO] = []
    ) {
        _viewModel = State(
            initialValue: ObjectifsViewModel(
                previewObjectifs: previewObjectifs,
                previewProgression: previewProgression
            )
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("\(viewModel.objectifs.count) objectifs enregistrés")
                        .foregroundStyle(.secondary)

                    Spacer()

                    NavigationLink {
                        ObjectifFormView(objectif: nil) {
                            Task { await viewModel.load() }
                        }
                    } label: {
                        Label("Ajouter", systemImage: "plus")
                            .fontWeight(.semibold)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.orange)
                }

                if viewModel.chargement {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                }

                if let erreur = viewModel.erreur {
                    Text(erreur).foregroundStyle(.red)
                }

                ForEach(viewModel.objectifs) { objectif in
                    ObjectifCardView(
                        objectif: objectif,
                        progression: viewModel.progression[objectif.id],
                        modifier: {
                            // Le lien de modification est présenté sous la carte.
                        },
                        supprimer: {
                            Task { await viewModel.delete(objectif) }
                        }
                    )
                }
            }
            .padding()
        }
        .background(Color(red: 0.98, green: 0.96, blue: 0.94))
        .navigationTitle("Mes objectifs")
        .task {
            await viewModel.load()
        }
    }
}

private struct ObjectifCardView: View {
    let objectif: ObjectifDTO
    let progression: AvancementObjectifDTO?
    let modifier: () -> Void
    let supprimer: () -> Void

    @State private var confirmerSuppression = false

    private var titre: String {
        switch objectif.unite {
        case .kcalJour: "Calories quotidiennes"
        case .minutesSemaine: "Durée d’activité"
        case .seancesSemaine: "Séances d’activité"
        case .kcalSemaine: "Calories brûlées"
        }
    }

    private var uniteTexte: String {
        switch objectif.unite {
        case .kcalJour: "kcal/jour"
        case .minutesSemaine: "minutes/semaine"
        case .seancesSemaine: "séances/semaine"
        case .kcalSemaine: "kcal/semaine"
        }
    }

    private var progressionTexte: String {
        switch objectif.unite {
        case .kcalJour: "Progression aujourd’hui"
        default: "Progression cette semaine"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(objectif.type == .caloriesQuotidiennes ? "ALIMENTATION" : "ACTIVITÉ")
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(Color.orange)

                    Text(titre)
                        .font(.headline)
                }

                Spacer()

                Text("\(NSDecimalNumber(decimal: objectif.valeurCible).stringValue) \(uniteTexte)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.orange)
                    .padding(8)
                    .background(Color.orange.opacity(0.15), in: Capsule())
            }

            HStack {
                Text(progressionTexte)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(
                    "\(NSDecimalNumber(decimal: progression?.valeurActuelle ?? 0).stringValue) / " +
                    "\(NSDecimalNumber(decimal: objectif.valeurCible).stringValue)"
                )
                .fontWeight(.semibold)
            }
            .font(.subheadline)

            ProgressView(value: min(progression?.pourcentage ?? 0, 100), total: 100)
                .tint(Color.orange)

            Divider()

            HStack {
                NavigationLink {
                    ObjectifFormView(objectif: objectif, onSave: {})
                } label: {
                    Text("Modifier")
                }
                .buttonStyle(.bordered)
                .tint(Color.orange)

                Spacer()

                Button("Supprimer", role: .destructive) {
                    confirmerSuppression = true
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .background(.white, in: RoundedRectangle(cornerRadius: 22))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.orange.opacity(0.65))
                .frame(width: 4)
                .padding(.vertical, 16)
        }
        .confirmationDialog(
            "Supprimer cet objectif ?",
            isPresented: $confirmerSuppression,
            titleVisibility: .visible
        ) {
            Button("Supprimer", role: .destructive, action: supprimer)
            Button("Annuler", role: .cancel) {}
        }
    }
}

#Preview("Mes objectifs") {
    let calories = ObjectifDTO(
        id: UUID(),
        type: .caloriesQuotidiennes,
        valeurCible: 2000,
        unite: .kcalJour
    )
    let seances = ObjectifDTO(
        id: UUID(),
        type: .activitePhysique,
        valeurCible: 4,
        unite: .seancesSemaine
    )
    let duree = ObjectifDTO(
        id: UUID(),
        type: .activitePhysique,
        valeurCible: 150,
        unite: .minutesSemaine
    )
    let caloriesBrulees = ObjectifDTO(
        id: UUID(),
        type: .activitePhysique,
        valeurCible: 1200,
        unite: .kcalSemaine
    )

    let avancements = [
        AvancementObjectifDTO(
            id: calories.id,
            type: calories.type,
            unite: calories.unite,
            valeurCible: 2000,
            valeurActuelle: 1420,
            pourcentage: 71,
            atteint: false
        ),
        AvancementObjectifDTO(
            id: seances.id,
            type: seances.type,
            unite: seances.unite,
            valeurCible: 4,
            valeurActuelle: 2,
            pourcentage: 50,
            atteint: false
        ),
        AvancementObjectifDTO(
            id: duree.id,
            type: duree.type,
            unite: duree.unite,
            valeurCible: 150,
            valeurActuelle: 95,
            pourcentage: 63.3,
            atteint: false
        ),
        AvancementObjectifDTO(
            id: caloriesBrulees.id,
            type: caloriesBrulees.type,
            unite: caloriesBrulees.unite,
            valeurCible: 1200,
            valeurActuelle: 730,
            pourcentage: 60.8,
            atteint: false
        )
    ]

    NavigationStack {
        ObjectifsView(
            previewObjectifs: [calories, seances, duree, caloriesBrulees],
            previewProgression: avancements
        )
    }
}
