import Fluent

struct CreateUtilisateur: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("utilisateur")
            .id()
            .field("nom", .string, .required)
            .field("prenom", .string, .required)
            .field("email", .string, .required)
            .field("mot_de_passe_hash", .string, .required)
            .field("taille_cm", .custom("DECIMAL(5,2)"))
            .field("poids_kg", .custom("DECIMAL(5,2)"))
            .unique(on: "email")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("utilisateur").delete()
    }
}