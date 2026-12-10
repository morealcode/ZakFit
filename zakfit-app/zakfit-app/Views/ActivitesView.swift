//
//  ActivitesView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

struct ActivitesView: View {
    @State private var viewModel: ActivitesViewModel
    @State private var activiteASupprimer: ActiviteDTO?

    init(previewActivites: [ActiviteDTO]? = nil) {
        _viewModel = State(
            initialValue: ActivitesViewModel(previewActivites: previewActivites)
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Activités")
                        .font(.largeTitle.bold())

                    Text("Mouvements et exercices")
                        .font(.title3)
                        .foregroundStyle(ZakFitColors.secondaryText)
                }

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

                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(viewModel.dureeTotale) min")
                            .font(.title.bold())
                        Text("durée totale")
                            .font(.subheadline)
                            .foregroundStyle(ZakFitColors.secondaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Rectangle()
                        .fill(ZakFitColors.accent.opacity(0.2))
                        .frame(width: 1, height: 54)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(formatCalories(viewModel.caloriesBrulees)) kcal")
                            .font(.title.bold())
                        Text("brûlées")
                            .font(.subheadline)
                            .foregroundStyle(ZakFitColors.secondaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 20)
                }
                .padding(20)
                .background(ZakFitColors.peach, in: RoundedRectangle(cornerRadius: 22))

                HStack {
                    Text("Activités du jour")
                        .font(.title3.bold())

                    Spacer()

                    Text("\(viewModel.activites.count) activité\(viewModel.activites.count == 1 ? "" : "s")")
                        .font(.subheadline)
                        .foregroundStyle(ZakFitColors.secondaryText)
                }

                if let erreur = viewModel.erreur {
                    Text(erreur).foregroundStyle(.red)
                }

                if viewModel.chargement {
                    ProgressView().frame(maxWidth: .infinity)
                }

                if viewModel.activites.isEmpty && !viewModel.chargement {
                    ContentUnavailableView(
                        "Aucune activité",
                        systemImage: "figure.walk",
                        description: Text("Ajoute une activité pour suivre tes exercices.")
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)
                }

                VStack(spacing: 0) {
                    ForEach(Array(viewModel.activites.enumerated()), id: \.element.id) { index, activite in
                        NavigationLink {
                            ActiviteFormView(activite: activite) {
                                Task { await viewModel.charger() }
                            }
                        } label: {
                            ActiviteRowView(activite: activite)
                        }
                        .buttonStyle(.plain)
                        .swipeActions {
                            Button("Supprimer", role: .destructive) {
                                activiteASupprimer = activite
                            }
                        }

                        if index < viewModel.activites.count - 1 {
                            Divider().padding(.leading, 78)
                        }
                    }
                }
                .background(.white, in: RoundedRectangle(cornerRadius: 20))

                Text("Modifiez la date ci-dessus pour consulter les activités passées.")
                    .font(.subheadline)
                    .foregroundStyle(ZakFitColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
            }
            .padding()
        }
        .background(ZakFitColors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            NavigationLink {
                ActiviteFormView(dateInitiale: viewModel.date) {
                    Task { await viewModel.charger() }
                }
            } label: {
                Label("Ajouter une activité", systemImage: "plus")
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
            "Supprimer cette activité ?",
            isPresented: Binding(
                get: { activiteASupprimer != nil },
                set: { if !$0 { activiteASupprimer = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Supprimer", role: .destructive) {
                guard let activiteASupprimer else { return }
                Task { await viewModel.supprimer(activiteASupprimer) }
            }
        }
        .task {
            await viewModel.charger()
        }
    }
}

private struct ActiviteRowView: View {
    let activite: ActiviteDTO

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: activite.type.symbole)
                .font(.title3)
                .foregroundStyle(ZakFitColors.accent)
                .frame(width: 52, height: 52)
                .background(ZakFitColors.peach.opacity(0.55), in: RoundedRectangle(cornerRadius: 16))

            VStack(alignment: .leading, spacing: 4) {
                Text(activite.type.titre)
                    .font(.headline)

                Text("\(heureLocale(activite.dateHeure)) · \(activite.dureeMinutes) min")
                    .font(.subheadline)
                    .foregroundStyle(ZakFitColors.secondaryText)
            }

            Spacer()

            if let calories = activite.caloriesBrulees {
                Text("\(formatCalories(calories)) kcal")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ZakFitColors.accent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(ZakFitColors.peach, in: Capsule())
            }
        }
        .padding(16)
        .contentShape(Rectangle())
    }
}

private func heureLocale(_ dateHeure: String) -> String {
    let formatter = ISO8601DateFormatter()
    let date = formatter.date(from: dateHeure)
        ?? {
            formatter.formatOptions.insert(.withFractionalSeconds)
            return formatter.date(from: dateHeure)
        }()

    guard let date else { return "--:--" }

    let heureFormatter = DateFormatter()
    heureFormatter.locale = Locale(identifier: "fr_FR")
    heureFormatter.timeStyle = .short
    return heureFormatter.string(from: date)
}

private func formatCalories(_ calories: Decimal) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = 0
    formatter.groupingSeparator = " "
    return formatter.string(from: NSDecimalNumber(decimal: calories)) ?? "0"
}

#Preview("Activités") {
    NavigationStack {
        ActivitesView(
            previewActivites: [
                ActiviteDTO(
                    id: UUID(),
                    type: .marche,
                    dateHeure: "2026-12-10T07:30:00Z",
                    dureeMinutes: 35,
                    caloriesBrulees: 160
                ),
                ActiviteDTO(
                    id: UUID(),
                    type: .musculation,
                    dateHeure: "2026-12-10T18:15:00Z",
                    dureeMinutes: 30,
                    caloriesBrulees: 250
                )
            ]
        )
    }
}
