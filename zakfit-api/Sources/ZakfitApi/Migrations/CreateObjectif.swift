import Fluent

struct CreateObjectif: AsyncMigration {
    func prepare(on database: any Database) async throws {
        let typeObjectif = try await database.enum("type_objectif")
            .case("calories_quotidiennes")
            .case("activite_physique")
            .create()

        let uniteObjectif = try await database.enum("unite_objectif")
            .case("kcal_jour")
            .case("minutes_semaine")
            .case("seances_semaine")
            .case("kcal_semaine")
            .create()

        try await database.schema("objectif")
            .id()
            .field(
                "utilisateur_id",
                .uuid,
                .required,
                .references("utilisateur", "id", onDelete: .cascade)
            )
            .field("type", typeObjectif, .required)
            .field("valeur_cible", .custom("DECIMAL(10,2)"), .required)
            .field("unite", uniteObjectif, .required)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("objectif").delete()
        try await database.enum("unite_objectif").delete()
        try await database.enum("type_objectif").delete()
    }
}