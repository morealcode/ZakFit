import Fluent

struct CreateLigneRepas: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("ligne_repas")
            .id()
            .field(
                "repas_id",
                .uuid,
                .required,
                .references("repas", "id", onDelete: .cascade)
            )
            .field(
                "aliment_id",
                .uuid,
                .required,
                .references("aliment", "id", onDelete: .restrict)
            )
            .field("quantite_grammes", .custom("DECIMAL(8,2)"), .required)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("ligne_repas").delete()
    }
}