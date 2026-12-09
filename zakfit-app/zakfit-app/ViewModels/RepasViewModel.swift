//
//  RepasViewModel.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class RepasViewModel {
    private let service = RepasService()
    private let utiliseDonneesPreview: Bool

    var date = Date()
    var repas: [RepasDTO]
    var chargement = false
    var erreur: String?

    var totalJournalier: NutritionRepasDTO {
        NutritionRepasDTO(
            calories: repas.reduce(0) { $0 + $1.nutrition.calories },
            proteines: repas.reduce(0) { $0 + $1.nutrition.proteines },
            glucides: repas.reduce(0) { $0 + $1.nutrition.glucides },
            lipides: repas.reduce(0) { $0 + $1.nutrition.lipides }
        )
    }

    init(previewRepas: [RepasDTO]? = nil) {
        repas = previewRepas ?? []
        utiliseDonneesPreview = previewRepas != nil
    }

    func charger() async {
        guard !utiliseDonneesPreview else { return }

        chargement = true
        erreur = nil
        defer { chargement = false }

        do {
            repas = try await service.repas(date: Self.dateAPI(date))
        } catch {
            erreur = error.localizedDescription
        }
    }

    func supprimer(_ repasASupprimer: RepasDTO) async {
        if utiliseDonneesPreview {
            repas.removeAll { $0.id == repasASupprimer.id }
            return
        }

        do {
            try await service.supprimer(id: repasASupprimer.id)
            await charger()
        } catch {
            erreur = error.localizedDescription
        }
    }

    static func dateAPI(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
