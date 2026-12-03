import Fluent
import Foundation
import Testing
import VaporTesting

@testable import ZakfitApi

private struct TestCredentials: Sendable {
    let userID: UUID
    let token: String
}

private struct TestFailure: Error {}

private actor TestValue<Value: Sendable> {
    private var storedValue: Value?

    func set(_ value: Value) {
        storedValue = value
    }

    func get() -> Value? {
        storedValue
    }
}

private func withTestApp(
    _ test: (Application) async throws -> Void
) async throws {
    try await withApp(configure: configure) { app in
        try await app.autoMigrate()

        do {
            try await test(app)
            try await app.autoRevert()
        } catch {
            try? await app.autoRevert()
            throw error
        }
    }
}

private func registerTestUser(
    on app: Application,
    email: String = "test-\(UUID().uuidString.lowercased())@example.test"
) async throws -> TestCredentials {
    let result = TestValue<TestCredentials>()

    try await app.testing().test(
        .POST,
        "api/auth/register",
        beforeRequest: { req in
            try req.content.encode(
                InscriptionRequestDTO(
                    nom: "Martin",
                    prenom: "Alex",
                    email: email,
                    motDePasse: "MotDePasse123!"
                )
            )
        },
        afterResponse: { res async throws in
            guard res.status == .ok else {
                throw TestFailure()
            }

            let response = try res.content.decode(AuthResponseDTO.self)
            await result.set(
                TestCredentials(
                    userID: response.utilisateur.id,
                    token: response.token
                )
            )
        }
    )

    guard let credentials = await result.get() else {
        throw TestFailure()
    }

    return credentials
}

private func makeTestAliment(
    on app: Application,
    nom: String = "Aliment-\(UUID().uuidString)"
) async throws -> Aliment {
    let aliment = Aliment()
    aliment.nom = nom
    aliment.caloriesPour100g = 200
    aliment.proteinesPour100g = 20
    aliment.glucidesPour100g = 25
    aliment.lipidesPour100g = 5

    try await aliment.save(on: app.db)
    return aliment
}

private func bearerHeaders(_ token: String) -> HTTPHeaders {
    var headers = HTTPHeaders()
    headers.add(name: "Authorization", value: "Bearer \(token)")
    return headers
}

@Suite("Tests des contrôleurs ZakFit", .serialized)
struct ControllersTests {
    @Test("Auth : inscription, connexion et utilisateur connecté")
    func authController() async throws {
        try await withTestApp { app in
            let credentials = try await registerTestUser(on: app)
            let email = "connexion-\(UUID().uuidString.lowercased())@example.test"

            // Crée un deuxième compte pour tester la connexion.
            _ = try await registerTestUser(on: app, email: email)

            try await app.testing().test(
                .POST,
                "api/auth/login",
                beforeRequest: { req in
                    try req.content.encode(
                        ConnexionRequestDTO(
                            email: email,
                            motDePasse: "MotDePasse123!"
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let response = try res.content.decode(AuthResponseDTO.self)
                    #expect(response.utilisateur.email == email)
                }
            )

            try await app.testing().test(
                .GET,
                "api/auth/me",
                headers: bearerHeaders(credentials.token),
                afterResponse: { res async in
                    #expect(res.status == .ok)
                }
            )

            try await app.testing().test(
                .POST,
                "api/auth/login",
                beforeRequest: { req in
                    try req.content.encode(
                        ConnexionRequestDTO(
                            email: email,
                            motDePasse: "mauvais-mot-de-passe"
                        )
                    )
                },
                afterResponse: { res async in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }

    @Test("Profil : lecture, modification et suppression")
    func profileController() async throws {
        try await withTestApp { app in
            let credentials = try await registerTestUser(on: app)
            let headers = bearerHeaders(credentials.token)

            try await app.testing().test(
                .GET,
                "api/profile",
                headers: headers,
                afterResponse: { res async in
                    #expect(res.status == .ok)
                }
            )

            try await app.testing().test(
                .PATCH,
                "api/profile",
                headers: headers,
                beforeRequest: { req in
                    try req.content.encode(
                        ModifierProfilRequestDTO(
                            nom: "Martin",
                            prenom: nil,
                            email: nil,
                            tailleCm: nil,
                            poidsKg: 72,
                            motDePasseActuel: nil,
                            nouveauMotDePasse: nil,
                            confirmationMotDePasse: nil
                        )
                    )
                },
                afterResponse: { res async in
                    #expect(res.status == .ok)
                }
            )

            try await app.testing().test(
                .DELETE,
                "api/profile",
                headers: headers,
                beforeRequest: { req in
                    try req.content.encode(
                        SupprimerCompteRequestDTO(
                            motDePasseActuel: "MotDePasse123!"
                        )
                    )
                },
                afterResponse: { res async in
                    #expect(res.status == .noContent)
                }
            )
        }
    }

    @Test("Objectifs : création, liste, modification et suppression")
    func objectifController() async throws {
        try await withTestApp { app in
            let credentials = try await registerTestUser(on: app)
            let headers = bearerHeaders(credentials.token)
            let objectifID = TestValue<UUID>()

            try await app.testing().test(
                .POST,
                "api/objectifs",
                headers: headers,
                beforeRequest: { req in
                    try req.content.encode(
                        EnregistrerObjectifRequestDTO(
                            type: .caloriesQuotidiennes,
                            valeurCible: 2200,
                            unite: .kcalJour
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let response = try res.content.decode(ObjectifResponseDTO.self)
                    await objectifID.set(response.id)
                }
            )

            guard let id = await objectifID.get() else {
                throw TestFailure()
            }

            try await app.testing().test(
                .GET,
                "api/objectifs",
                headers: headers,
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let objectifs = try res.content.decode([ObjectifResponseDTO].self)
                    #expect(objectifs.count == 1)
                }
            )

            try await app.testing().test(
                .PATCH,
                "api/objectifs/\(id.uuidString)",
                headers: headers,
                beforeRequest: { req in
                    try req.content.encode(
                        EnregistrerObjectifRequestDTO(
                            type: .caloriesQuotidiennes,
                            valeurCible: 2000,
                            unite: .kcalJour
                        )
                    )
                },
                afterResponse: { res async in
                    #expect(res.status == .ok)
                }
            )

            try await app.testing().test(
                .DELETE,
                "api/objectifs/\(id.uuidString)",
                headers: headers,
                afterResponse: { res async in
                    #expect(res.status == .noContent)
                }
            )
        }
    }

    @Test("Aliments : recherche protégée")
    func alimentController() async throws {
        try await withTestApp { app in
            let credentials = try await registerTestUser(on: app)
            let headers = bearerHeaders(credentials.token)

            _ = try await makeTestAliment(on: app, nom: "Pomme de test")

            try await app.testing().test(
                .GET,
                "api/aliments?recherche=Pomme",
                headers: headers,
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let aliments = try res.content.decode([AlimentResponseDTO].self)
                    #expect(aliments.count == 1)
                    #expect(aliments[0].nom == "Pomme de test")
                }
            )

            try await app.testing().test(
                .GET,
                "api/aliments?recherche=Pomme",
                afterResponse: { res async in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }

    @Test("Repas : création, lecture, modification et suppression")
    func repasController() async throws {
        try await withTestApp { app in
            let credentials = try await registerTestUser(on: app)
            let headers = bearerHeaders(credentials.token)
            let aliment = try await makeTestAliment(on: app)
            let alimentID = try aliment.requireID()
            let repasID = TestValue<UUID>()
            let dateHeure = "2026-12-03T12:30:00Z"

            let repasInitial = CreerRepasRequestDTO(
                type: .dejeuner,
                dateHeure: dateHeure,
                lignes: [
                    CreerLigneRepasRequestDTO(
                        alimentId: alimentID,
                        quantiteGrammes: 100
                    )
                ]
            )

            try await app.testing().test(
                .POST,
                "api/repas",
                headers: headers,
                beforeRequest: { req in
                    try req.content.encode(repasInitial)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let response = try res.content.decode(RepasResponseDTO.self)
                    #expect(response.nutrition.calories == 200)
                    await repasID.set(response.id)
                }
            )

            guard let id = await repasID.get() else {
                throw TestFailure()
            }

            let repasModifie = CreerRepasRequestDTO(
                type: .dejeuner,
                dateHeure: dateHeure,
                lignes: [
                    CreerLigneRepasRequestDTO(
                        alimentId: alimentID,
                        quantiteGrammes: 150
                    )
                ]
            )

            try await app.testing().test(
                .PATCH,
                "api/repas/\(id.uuidString)",
                headers: headers,
                beforeRequest: { req in
                    try req.content.encode(repasModifie)
                },
                afterResponse: { res async in
                    #expect(res.status == .ok)
                }
            )

            try await app.testing().test(
                .GET,
                "api/repas?date=2026-12-03",
                headers: headers,
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let repas = try res.content.decode([RepasResponseDTO].self)
                    #expect(repas.count == 1)
                }
            )

            try await app.testing().test(
                .DELETE,
                "api/repas/\(id.uuidString)",
                headers: headers,
                afterResponse: { res async in
                    #expect(res.status == .noContent)
                }
            )
        }
    }

    @Test("Activités : création, lecture, modification et suppression")
    func activiteController() async throws {
        try await withTestApp { app in
            let credentials = try await registerTestUser(on: app)
            let headers = bearerHeaders(credentials.token)
            let activiteID = TestValue<UUID>()
            let dateHeure = "2026-12-03T14:30:00Z"

            try await app.testing().test(
                .POST,
                "api/activites",
                headers: headers,
                beforeRequest: { req in
                    try req.content.encode(
                        ActiviteRequestDTO(
                            type: .cardio,
                            dateHeure: dateHeure,
                            dureeMinutes: 45,
                            caloriesBrulees: 320
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let response = try res.content.decode(ActiviteResponseDTO.self)
                    await activiteID.set(response.id)
                }
            )

            guard let id = await activiteID.get() else {
                throw TestFailure()
            }

            try await app.testing().test(
                .GET,
                "api/activites?date=2026-12-03",
                headers: headers,
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let activites = try res.content.decode([ActiviteResponseDTO].self)
                    #expect(activites.count == 1)
                }
            )

            try await app.testing().test(
                .PATCH,
                "api/activites/\(id.uuidString)",
                headers: headers,
                beforeRequest: { req in
                    try req.content.encode(
                        ActiviteRequestDTO(
                            type: .marche,
                            dateHeure: dateHeure,
                            dureeMinutes: 30,
                            caloriesBrulees: nil
                        )
                    )
                },
                afterResponse: { res async in
                    #expect(res.status == .ok)
                }
            )

            try await app.testing().test(
                .DELETE,
                "api/activites/\(id.uuidString)",
                headers: headers,
                afterResponse: { res async in
                    #expect(res.status == .noContent)
                }
            )
        }
    }

    @Test("Tableau de bord : totaux journaliers et objectifs")
    func tableauDeBordController() async throws {
        try await withTestApp { app in
            let credentials = try await registerTestUser(on: app)
            let aliment = try await makeTestAliment(on: app)
            let alimentID = try aliment.requireID()

            var calendar = Calendar(identifier: .iso8601)
            calendar.timeZone = TimeZone(secondsFromGMT: 0)!

            let jour = calendar.startOfDay(for: Date())
            let dateHeure = calendar.date(
                bySettingHour: 12,
                minute: 0,
                second: 0,
                of: jour
            )!

            let dateFormatter = DateFormatter()
            dateFormatter.locale = Locale(identifier: "en_US_POSIX")
            dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)
            dateFormatter.dateFormat = "yyyy-MM-dd"
            let dateQuery = dateFormatter.string(from: jour)

            let repas = Repas()
            repas.$utilisateur.id = credentials.userID
            repas.dateHeure = dateHeure
            repas.type = .dejeuner
            try await repas.save(on: app.db)

            let ligne = LigneRepas()
            ligne.$repas.id = try repas.requireID()
            ligne.$aliment.id = alimentID
            ligne.quantiteGrammes = 100
            try await ligne.save(on: app.db)

            let activite = Activite()
            activite.$utilisateur.id = credentials.userID
            activite.type = .cardio
            activite.dateHeure = dateHeure
            activite.dureeMinutes = 30
            activite.caloriesBrulees = 200
            try await activite.save(on: app.db)

            let objectifCalories = Objectif()
            objectifCalories.$utilisateur.id = credentials.userID
            objectifCalories.type = .caloriesQuotidiennes
            objectifCalories.valeurCible = 400
            objectifCalories.unite = .kcalJour
            try await objectifCalories.save(on: app.db)

            let headers = bearerHeaders(credentials.token)

            try await app.testing().test(
                .GET,
                "api/tableau-de-bord?date=\(dateQuery)",
                headers: headers,
                afterResponse: { res async throws in
                    #expect(res.status == .ok)

                    let tableau = try res.content.decode(
                        TableauDeBordResponseDTO.self
                    )

                    #expect(tableau.nutrition.calories == 200)
                    #expect(tableau.activite.nombreSeances == 1)
                    #expect(tableau.activite.dureeTotaleMinutes == 30)
                    #expect(
                        tableau.objectifs.first(where: { $0.unite == .kcalJour })?
                            .valeurActuelle == 200
                    )
                }
            )
        }
    }
}
