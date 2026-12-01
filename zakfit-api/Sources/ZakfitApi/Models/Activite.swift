import Foundation
import Fluent

final class Activite: Model, @unchecked Sendable {
    static let schema = "activite"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "utilisateur_id")
    var utilisateur: Utilisateur

    @Enum(key: "type")
    var type: TypeActivite

    @Field(key: "date_heure")
    var dateHeure: Date

    @Field(key: "duree_minutes")
    var dureeMinutes: Int

    @OptionalField(key: "calories_brulees")
    var caloriesBrulees: Decimal?

    init() {}
}