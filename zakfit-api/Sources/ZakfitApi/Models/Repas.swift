import Foundation
import Fluent

final class Repas: Model, @unchecked Sendable {
    static let schema = "repas"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "utilisateur_id")
    var utilisateur: Utilisateur

    @Field(key: "date_heure")
    var dateHeure: Date

    @Enum(key: "type")
    var type: TypeRepas

    @Children(for: \.$repas)
    var lignes: [LigneRepas]

    init() {}
}