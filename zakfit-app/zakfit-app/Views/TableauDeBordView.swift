//
//  TableauDeBordView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

struct TableauDeBordView: View {
    @State private var viewModel: TableauDeBordViewModel

    init(previewDonnees: TableauDeBordDTO? = nil) {
        _viewModel = State(
            initialValue: TableauDeBordViewModel(
                previewDonnees: previewDonnees
            )
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                dateSelector

                if let erreur = viewModel.messageErreur {
                    Text(erreur)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if viewModel.estEnChargement {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                } else if let donnees = viewModel.donnees {
                    objectifsSection(donnees.objectifs)
                    activitesSection(donnees.activite)

                    Text("Utilisez le sélecteur de date pour consulter votre historique.")
                        .font(.subheadline)
                        .foregroundStyle(ZakFitColors.secondaryText)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal)
                } else if viewModel.messageErreur == nil {
                    ContentUnavailableView(
                        "Aucune donnée",
                        systemImage: "chart.bar",
                        description: Text("Aucune donnée disponible pour cette date.")
                    )
                }
            }
            .padding()
        }
        .background(ZakFitColors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.charger()
        }
        .onChange(of: viewModel.date) { _, _ in
            Task { await viewModel.charger() }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Tableau de bord")
                .font(.largeTitle.bold())

            Text(dateAffichee(viewModel.date))
                .font(.title3)
                .foregroundStyle(ZakFitColors.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
    }

    private var dateSelector: some View {
        HStack {
            Label("Date consultée", systemImage: "calendar")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ZakFitColors.accent)

            Spacer()

            DatePicker(
                "Date consultée",
                selection: $viewModel.date,
                displayedComponents: .date
            )
            .labelsHidden()
            .tint(ZakFitColors.accent)
        }
        .padding()
        .background(.white, in: RoundedRectangle(cornerRadius: 18))
    }

    private func objectifsSection(
        _ objectifs: [AvancementObjectifDTO]
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("VOS REPÈRES")
                .font(.caption.bold())
                .tracking(1.5)
                .foregroundStyle(ZakFitColors.accent)

            HStack {
                Text("Avancement des objectifs")
                    .font(.title2.bold())

                Spacer()

                Text("\(objectifs.count) objectifs")
                    .font(.subheadline)
                    .foregroundStyle(ZakFitColors.secondaryText)
            }

            ForEach(objectifs, id: \.id) { objectif in
                objectifCard(objectif)
            }
        }
    }

    private func objectifCard(_ objectif: AvancementObjectifDTO) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(objectif.titre)
                        .font(.headline)

                    Text(objectif.unite == .kcalJour ? "aujourd’hui" : "cette semaine")
                        .font(.subheadline)
                        .foregroundStyle(ZakFitColors.secondaryText)
                }

                Spacer()

                Image(systemName: objectif.type == .caloriesQuotidiennes
                      ? "fork.knife" : "heart.text.square")
                    .foregroundStyle(ZakFitColors.accent)
                    .padding(12)
                    .background(ZakFitColors.peach.opacity(0.45),
                                in: RoundedRectangle(cornerRadius: 14))
            }

            HStack {
                Text(viewModel.progressionAffichee(objectif))
                    .font(.title3.bold())

                Spacer()

                Text("\(viewModel.pourcentageAffiche(objectif)) %")
                    .font(.subheadline.bold())
                    .foregroundStyle(ZakFitColors.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(ZakFitColors.peach, in: Capsule())
            }

            ProgressView(value: min(max(objectif.pourcentage / 100, 0), 1))
                .tint(ZakFitColors.accent)
        }
        .padding(18)
        .background(.white, in: RoundedRectangle(cornerRadius: 20))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3)
                .fill(ZakFitColors.accent.opacity(0.55))
                .frame(width: 4)
                .padding(.vertical, 12)
        }
    }

    private func activitesSection(_ activite: ResumeActiviteDTO) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("MOUVEMENT")
                        .font(.caption.bold())
                        .tracking(1.5)
                        .foregroundStyle(ZakFitColors.accent)

                    Text("Activités du jour")
                        .font(.title2.bold())
                }

                Spacer()

                Image(systemName: "heart.text.square")
                    .foregroundStyle(ZakFitColors.accent)
                    .padding(12)
                    .background(ZakFitColors.peach.opacity(0.45),
                                in: RoundedRectangle(cornerRadius: 14))
            }

            HStack(spacing: 0) {
                statistique("\(activite.nombreSeances)", titre: "activités")
                Divider()
                statistique("\(activite.dureeTotaleMinutes)", titre: "minutes")
                Divider()
                statistique(
                    formatCalories(activite.caloriesBrulees),
                    titre: "kcal brûlées"
                )
            }
            .frame(height: 82)
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(ZakFitColors.fieldBorder, lineWidth: 1)
            }
        }
        .padding(18)
        .background(.white, in: RoundedRectangle(cornerRadius: 20))
    }

    private func statistique(_ valeur: String, titre: String) -> some View {
        VStack(spacing: 6) {
            Text(valeur)
                .font(.title2.bold())

            Text(titre)
                .font(.caption)
                .foregroundStyle(ZakFitColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }

    private func dateAffichee(_ date: Date) -> String {
        date.formatted(
            .dateTime.locale(Locale(identifier: "fr_FR"))
                .weekday(.wide)
                .day()
                .month(.wide)
        ).capitalized
    }

    private func formatCalories(_ valeur: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        formatter.groupingSeparator = " "
        return formatter.string(from: NSDecimalNumber(decimal: valeur)) ?? "0"
    }
}

#Preview("Tableau de bord") {
    NavigationStack {
        TableauDeBordView(
            previewDonnees: TableauDeBordDTO(
                date: "2026-12-10",
                nutrition: NutritionJournaliereDTO(
                    calories: 1420,
                    proteines: 98,
                    glucides: 154,
                    lipides: 49
                ),
                activite: ResumeActiviteDTO(
                    nombreSeances: 2,
                    dureeTotaleMinutes: 65,
                    caloriesBrulees: 410
                ),
                objectifs: [
                    AvancementObjectifDTO(
                        id: UUID(),
                        type: .caloriesQuotidiennes,
                        unite: .kcalJour,
                        valeurCible: 2000,
                        valeurActuelle: 1420,
                        pourcentage: 71,
                        atteint: false
                    ),
                    AvancementObjectifDTO(
                        id: UUID(),
                        type: .activitePhysique,
                        unite: .seancesSemaine,
                        valeurCible: 4,
                        valeurActuelle: 2,
                        pourcentage: 50,
                        atteint: false
                    ),
                    AvancementObjectifDTO(
                        id: UUID(),
                        type: .activitePhysique,
                        unite: .minutesSemaine,
                        valeurCible: 150,
                        valeurActuelle: 95,
                        pourcentage: 63,
                        atteint: false
                    ),
                    AvancementObjectifDTO(
                        id: UUID(),
                        type: .activitePhysique,
                        unite: .kcalSemaine,
                        valeurCible: 1200,
                        valeurActuelle: 730,
                        pourcentage: 61,
                        atteint: false
                    )
                ]
            )
        )
    }
}
