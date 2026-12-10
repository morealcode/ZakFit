//
//  TableauDeBordViewModel.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class TableauDeBordViewModel {
    private let service = TableauDeBordService()
    private let utiliseDonneesPreview: Bool

    var date = Date()
    var donnees: TableauDeBordDTO?
    var estEnChargement = false
    var messageErreur: String?

    init(previewDonnees: TableauDeBordDTO? = nil) {
        donnees = previewDonnees
        utiliseDonneesPreview = previewDonnees != nil
    }

    func charger() async {
        guard !utiliseDonneesPreview else { return }

        estEnChargement = true
        messageErreur = nil
        defer { estEnChargement = false }

        do {
            donnees = try await service.charger(
                date: Self.dateAPI(date)
            )
        } catch {
            messageErreur = error.localizedDescription
        }
    }

    static func dateAPI(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
    
    func progressionAffichee(_ objectif: AvancementObjectifDTO) -> String {
        "\(format(objectif.valeurActuelle)) / \(format(objectif.valeurCible)) \(objectif.uniteAffichee)"
    }

    private func format(_ valeur: Decimal) -> String {
        let nombre = NSDecimalNumber(decimal: valeur).doubleValue

        return nombre.rounded() == nombre
            ? String(Int(nombre))
            : String(format: "%.1f", nombre)
    }
    
    func pourcentageAffiche(_ objectif: AvancementObjectifDTO) -> Int {
        max(0, min(100, Int(objectif.pourcentage.rounded())))
    }
}

extension AvancementObjectifDTO {
    var titre: String {
        switch (type, unite) {
        case (.caloriesQuotidiennes, _):
            "Calories quotidiennes"
        case (.activitePhysique, .seancesSemaine):
            "Séances d’activité"
        case (.activitePhysique, .minutesSemaine):
            "Durée d’activité"
        case (.activitePhysique, .kcalSemaine):
            "Calories brûlées"
        default:
            "Objectif d’activité"
        }
    }
    
    var uniteAffichee: String {
        switch unite {
        case .kcalJour, .kcalSemaine:
            "kcal"
        case .minutesSemaine:
            "minutes"
        case .seancesSemaine:
            "séances"
        }
    }
}
