//
//  ObjectifFormViewModel.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class ObjectifFormViewModel {
    private let service = ObjectifService()

    var type: TypeObjectif
    var unite: UniteObjectif
    var valeurCible: String
    var chargement = false
    var erreur: String?

    var unitesDisponibles: [UniteObjectif] {
        switch type {
        case .caloriesQuotidiennes:
            [.kcalJour]
        case .activitePhysique:
            [.seancesSemaine, .minutesSemaine, .kcalSemaine]
        }
    }

    init(objectif: ObjectifDTO? = nil) {
        type = objectif?.type ?? .caloriesQuotidiennes
        unite = objectif?.unite ?? .kcalJour
        valeurCible = objectif.map {
            NSDecimalNumber(decimal: $0.valeurCible).stringValue
        } ?? ""
    }

    func choisir(_ type: TypeObjectif) {
        self.type = type
        unite = type == .caloriesQuotidiennes ? .kcalJour : .seancesSemaine
    }

    func enregistrer(objectif: ObjectifDTO?) async -> Bool {
        guard let cible = Decimal(
            string: valeurCible.replacingOccurrences(of: ",", with: "."),
            locale: Locale(identifier: "en_US_POSIX")
        ), cible > 0 else {
            erreur = "Saisis une valeur supérieure à zéro."
            return false
        }

        chargement = true
        defer { chargement = false }

        do {
            let input = EnregistrerObjectifRequestDTO(
                type: type,
                valeurCible: cible,
                unite: unite
            )

            if let objectif {
                _ = try await service.update(id: objectif.id, input: input)
            } else {
                _ = try await service.create(input)
            }
            return true
        } catch {
            erreur = error.localizedDescription
            return false
        }
    }
}
