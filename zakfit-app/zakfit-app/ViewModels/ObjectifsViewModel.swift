//
//  ObjectifsViewModel.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class ObjectifsViewModel {
    private let service = ObjectifService()

    var objectifs: [ObjectifDTO] = []
    var progression: [UUID: AvancementObjectifDTO] = [:]
    var chargement = false
    var erreur: String?
    
    private let utiliseDonneesPreview: Bool

    init(
        previewObjectifs: [ObjectifDTO]? = nil,
        previewProgression: [AvancementObjectifDTO] = []
    ) {
        self.objectifs = previewObjectifs ?? []
        self.progression = Dictionary(
            uniqueKeysWithValues: previewProgression.map { ($0.id, $0) }
        )
        self.utiliseDonneesPreview = previewObjectifs != nil
    }

    func load() async {
        guard !utiliseDonneesPreview else { return }
        
        chargement = true
        defer { chargement = false }

        do {
            async let objectifsTask = service.load()
            async let progressionTask = service.loadProgression(date: Self.todayString())

            let (objectifs, avancements) = try await (objectifsTask, progressionTask)
            self.objectifs = objectifs
            progression = Dictionary(
                uniqueKeysWithValues: avancements.map { ($0.id, $0) }
            )
        } catch {
            erreur = error.localizedDescription
        }
    }

    func delete(_ objectif: ObjectifDTO) async {
        if utiliseDonneesPreview {
            objectifs.removeAll { $0.id == objectif.id }
            progression.removeValue(forKey: objectif.id)
            return
        }
        
        do {
            try await service.delete(id: objectif.id)
            await load()
        } catch {
            erreur = error.localizedDescription
        }
    }

    static func todayString() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}
