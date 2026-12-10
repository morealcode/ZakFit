//
//  ActivitesViewModel.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class ActivitesViewModel {
    private let service = ActiviteService()
    private let utiliseDonneesPreview: Bool

    var date = Date()
    var activites: [ActiviteDTO]
    var chargement = false
    var erreur: String?

    var dureeTotale: Int {
        activites.reduce(0) { $0 + $1.dureeMinutes }
    }

    var caloriesBrulees: Decimal {
        activites.reduce(0) { $0 + ($1.caloriesBrulees ?? 0) }
    }

    init(previewActivites: [ActiviteDTO]? = nil) {
        activites = previewActivites ?? []
        utiliseDonneesPreview = previewActivites != nil
    }

    func charger() async {
        guard !utiliseDonneesPreview else { return }

        chargement = true
        erreur = nil
        defer { chargement = false }

        do {
            activites = try await service.charger(date: Self.dateAPI(date))
        } catch {
            erreur = error.localizedDescription
        }
    }

    func supprimer(_ activite: ActiviteDTO) async {
        if utiliseDonneesPreview {
            activites.removeAll { $0.id == activite.id }
            return
        }

        do {
            try await service.supprimer(id: activite.id)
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
