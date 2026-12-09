//
//  RepasFormViewModel.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class LigneRepasBrouillon: Identifiable {
    let id = UUID()
    let aliment: AlimentDTO
    var quantite = "100"

    init(aliment: AlimentDTO, quantite: String = "100") {
        self.aliment = aliment
        self.quantite = quantite
    }

    var quantiteDecimal: Decimal? {
        Decimal(
            string: quantite.replacingOccurrences(of: ",", with: "."),
            locale: Locale(identifier: "en_US_POSIX")
        )
    }

    var calories: Decimal {
        guard let quantiteDecimal else { return 0 }
        return aliment.caloriesPour100g * quantiteDecimal / 100
    }
}

@MainActor
@Observable
final class RepasFormViewModel {
    private let service = RepasService()

    var type: TypeRepas
    var dateHeure: Date
    var lignes: [LigneRepasBrouillon]
    var recherche = ""
    var alimentsTrouves: [AlimentDTO] = []
    var chargement = false
    var erreur: String?

    var repasExistant: RepasDTO?

    var nutrition: NutritionRepasDTO {
        NutritionRepasDTO(
            calories: lignes.reduce(0) { $0 + $1.calories },
            proteines: total(\.proteinesPour100g),
            glucides: total(\.glucidesPour100g),
            lipides: total(\.lipidesPour100g)
        )
    }

    var peutEnregistrer: Bool {
        !lignes.isEmpty && lignes.allSatisfy {
            guard let quantite = $0.quantiteDecimal else { return false }
            return quantite > 0
        }
    }

    init(repas: RepasDTO? = nil, dateInitiale: Date = Date()) {
        repasExistant = repas
        type = repas?.type ?? .dejeuner
        dateHeure = repas.flatMap(Self.parseDate) ?? dateInitiale
        lignes = repas?.lignes.map {
            LigneRepasBrouillon(
                aliment: $0.aliment,
                quantite: NSDecimalNumber(decimal: $0.quantiteGrammes).stringValue
            )
        } ?? []
    }

    func rechercherAliments() async {
        let terme = recherche.trimmingCharacters(in: .whitespacesAndNewlines)

        guard terme.count >= 2 else {
            alimentsTrouves = []
            return
        }

        do {
            alimentsTrouves = try await service.rechercherAliments(terme)
        } catch {
            erreur = error.localizedDescription
        }
    }

    func ajouter(_ aliment: AlimentDTO) {
        lignes.append(LigneRepasBrouillon(aliment: aliment))
        alimentsTrouves = []
        recherche = ""
    }

    func retirer(_ ligne: LigneRepasBrouillon) {
        lignes.removeAll { $0.id == ligne.id }
    }

    func enregistrer() async -> Bool {
        guard peutEnregistrer else {
            erreur = "Ajoute au moins un aliment et vérifie les quantités."
            return false
        }

        let input = CreerRepasRequestDTO(
            type: type,
            dateHeure: ISO8601DateFormatter().string(from: dateHeure),
            lignes: lignes.compactMap { ligne in
                guard let quantite = ligne.quantiteDecimal else { return nil }
                return CreerLigneRepasRequestDTO(
                    alimentId: ligne.aliment.id,
                    quantiteGrammes: quantite
                )
            }
        )

        chargement = true
        erreur = nil
        defer { chargement = false }

        do {
            if let repasExistant {
                _ = try await service.modifier(id: repasExistant.id, input: input)
            } else {
                _ = try await service.creer(input)
            }
            return true
        } catch {
            erreur = error.localizedDescription
            return false
        }
    }

    private func total(
        _ keyPath: KeyPath<AlimentDTO, Decimal>
    ) -> Decimal {
        lignes.reduce(0) { somme, ligne in
            guard let quantite = ligne.quantiteDecimal else { return somme }
            return somme + ligne.aliment[keyPath: keyPath] * quantite / 100
        }
    }

    private static func parseDate(_ repas: RepasDTO) -> Date? {
        ISO8601DateFormatter().date(from: repas.dateHeure)
    }
}
