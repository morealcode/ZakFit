import Fluent

struct CreateRepas: AsyncMigration {
    func prepare(on database: any Database) async throws {
        let typeRepas = try await database.enum("type_repas")
            .case("petit_dejeuner")
            .case("dejeuner")
            .case("diner")
            .case("collation")
            .create()

        try await database.schema("repas")
            .id()
            .field(
                "utilisateur_id",
                .uuid,
                .required,
                .references("utilisateur", "id", onDelete: .cascade)
            )
            .field("date_heure", .datetime, .required)
            .field("type", typeRepas, .required)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("repas").delete()
        try await database.enum("type_repas").delete()
    }
}