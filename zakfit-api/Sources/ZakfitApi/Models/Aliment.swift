import Foundation
import Fluent

final class Aliment: Model, @unchecked Sendable {
    static let schema = "aliment"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "nom")
    var nom: String

    @Field(key: "calories_pour_100g")
    var caloriesPour100g: Decimal

    @Field(key: "proteines_pour_100g")
    var proteinesPour100g: Decimal

    @Field(key: "glucides_pour_100g")
    var glucidesPour100g: Decimal

    @Field(key: "lipides_pour_100g")
    var lipidesPour100g: Decimal

    @Children(for: \.$aliment)
    var lignes: [LigneRepas]

    init() {}
}