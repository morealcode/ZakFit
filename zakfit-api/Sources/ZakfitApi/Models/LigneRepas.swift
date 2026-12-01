import Foundation
import Fluent

final class LigneRepas: Model, @unchecked Sendable {
    static let schema = "ligne_repas"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "repas_id")
    var repas: Repas

    @Parent(key: "aliment_id")
    var aliment: Aliment

    @Field(key: "quantite_grammes")
    var quantiteGrammes: Decimal

    init() {}
}