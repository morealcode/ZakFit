import Foundation
import Fluent

final class Utilisateur: Model, @unchecked Sendable {
    static let schema = "utilisateur"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "nom")
    var nom: String

    @Field(key: "prenom")
    var prenom: String

    @Field(key: "email")
    var email: String

    @Field(key: "mot_de_passe_hash")
    var motDePasseHash: String

    @OptionalField(key: "taille_cm")
    var tailleCm: Decimal?

    @OptionalField(key: "poids_kg")
    var poidsKg: Decimal?

    @Children(for: \.$utilisateur)
    var repas: [Repas]

    @Children(for: \.$utilisateur)
    var activites: [Activite]

    @Children(for: \.$utilisateur)
    var objectifs: [Objectif]

    init() {}
}