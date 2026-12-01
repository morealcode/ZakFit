import Fluent

struct CreateAliment: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("aliment")
            .id()
            .field("nom", .string, .required)
            .field("calories_pour_100g", .custom("DECIMAL(8,2)"), .required)
            .field("proteines_pour_100g", .custom("DECIMAL(7,2)"), .required)
            .field("glucides_pour_100g", .custom("DECIMAL(7,2)"), .required)
            .field("lipides_pour_100g", .custom("DECIMAL(7,2)"), .required)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("aliment").delete()
    }
}