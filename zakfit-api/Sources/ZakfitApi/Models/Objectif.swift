import Foundation
import Fluent

final class Objectif: Model, @unchecked Sendable {
    static let schema = "objectif"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "utilisateur_id")
    var utilisateur: Utilisateur

    @Enum(key: "type")
    var type: TypeObjectif

    @Field(key: "valeur_cible")
    var valeurCible: Decimal

    @Enum(key: "unite")
    var unite: UniteObjectif

    init() {}
}