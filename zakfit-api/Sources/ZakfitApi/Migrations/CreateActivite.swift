import Fluent

struct CreateActivite: AsyncMigration {
    func prepare(on database: any Database) async throws {
        let typeActivite = try await database.enum("type_activite")
            .case("cardio")
            .case("musculation")
            .case("yoga")
            .case("marche")
            .create()

        try await database.schema("activite")
            .id()
            .field(
                "utilisateur_id",
                .uuid,
                .required,
                .references("utilisateur", "id", onDelete: .cascade)
            )
            .field("type", typeActivite, .required)
            .field("date_heure", .datetime, .required)
            .field("duree_minutes", .uint32, .required)
            .field("calories_brulees", .custom("DECIMAL(8,2)"))
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("activite").delete()
        try await database.enum("type_activite").delete()
    }
}