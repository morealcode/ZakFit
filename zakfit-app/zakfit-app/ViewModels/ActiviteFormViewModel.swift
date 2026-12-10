//
//  ActiviteFormViewModel.swift
//  zakfit-app
//
//  Created by morealcode on 10/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class ActiviteFormViewModel {
    private let service = ActiviteService()
    private let activiteExistante: ActiviteDTO?

    var type: TypeActivite
    var dateHeure: Date
    var duree = ""
    var calories = ""
    var chargement = false
    var erreur: String?
    
    var estModification: Bool {
        activiteExistante != nil
    }

    init(activite: ActiviteDTO? = nil, dateInitiale: Date = Date()) {
        activiteExistante = activite
        type = activite?.type ?? .cardio
        dateHeure = activite.flatMap(Self.parseDate) ?? dateInitiale
        duree = activite.map { String($0.dureeMinutes) } ?? ""
        calories = activite?.caloriesBrulees.map {
            NSDecimalNumber(decimal: $0).stringValue
        } ?? ""
    }

    func enregistrer() async -> Bool {
        guard let dureeMinutes = Int(duree), dureeMinutes > 0 else {
            erreur = "La durée doit être un nombre supérieur à zéro."
            return false
        }

        let caloriesNettoyees = calories
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")

        let caloriesDecimal: Decimal?
        if caloriesNettoyees.isEmpty {
            caloriesDecimal = nil
        } else if let value = Decimal(
            string: caloriesNettoyees,
            locale: Locale(identifier: "en_US_POSIX")
        ), value >= 0 {
            caloriesDecimal = value
        } else {
            erreur = "Les calories doivent être un nombre positif ou nul."
            return false
        }

        let input = ActiviteRequestDTO(
            type: type,
            dateHeure: ISO8601DateFormatter().string(from: dateHeure),
            dureeMinutes: dureeMinutes,
            caloriesBrulees: caloriesDecimal
        )

        chargement = true
        erreur = nil
        defer { chargement = false }

        do {
            if let activiteExistante {
                _ = try await service.modifier(id: activiteExistante.id, input: input)
            } else {
                _ = try await service.creer(input)
            }
            return true
        } catch {
            erreur = error.localizedDescription
            return false
        }
    }

    private static func parseDate(_ activite: ActiviteDTO) -> Date? {
        let formatter = ISO8601DateFormatter()

        if let date = formatter.date(from: activite.dateHeure) {
            return date
        }

        formatter.formatOptions.insert(.withFractionalSeconds)
        return formatter.date(from: activite.dateHeure)
    }
}
