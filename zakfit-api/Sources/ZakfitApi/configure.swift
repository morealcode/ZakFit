import Foundation
import NIOSSL
import Fluent
import FluentMySQLDriver
import JWT
import Vapor

/// configures your application
func configure(_ app: Application) async throws {

    // CORS configuration
    let corsConfiguration = CORSMiddleware.Configuration(
        allowedOrigin: .none,
        allowedMethods: [.GET, .POST, .PATCH, .DELETE, .OPTIONS],
        allowedHeaders: [.accept, .authorization, .contentType, .origin],
        allowCredentials: false
    )

    app.middleware.use(
        CORSMiddleware(configuration: corsConfiguration),
        at: .beginning
    )

    // serve files from /Public folder
    app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))

    let databaseName: String

    if app.environment == .testing {
        databaseName = Environment.get("TEST_DATABASE_NAME") ?? "zakfit_test"
    } else {
        databaseName = Environment.get("DATABASE_NAME") ?? "zakfit"
    }

    app.databases.use(DatabaseConfigurationFactory.mysql(
        hostname: Environment.get("DATABASE_HOST") ?? "localhost",
        port: Environment.get("DATABASE_PORT").flatMap(Int.init(_:)) ?? MySQLConfiguration.ianaPortNumber,
        username: Environment.get("DATABASE_USERNAME") ?? "root",
        password: Environment.get("DATABASE_PASSWORD") ?? "",
        database: databaseName
    ), as: .mysql)

    // migrations
    app.migrations.add(CreateUtilisateur())
    app.migrations.add(CreateAliment())
    app.migrations.add(CreateRepas())
    app.migrations.add(CreateActivite())
    app.migrations.add(CreateObjectif())
    app.migrations.add(CreateLigneRepas())

    // JWT
    let jwtSecret: String

    if app.environment == .testing {
        jwtSecret = "zakfit-test-secret-key-minimum-32-chars"
    } else if let secret = Environment.get("JWT_SECRET"),
            secret.utf8.count >= 32 {
        jwtSecret = secret
    } else {
        throw Abort(
            .internalServerError,
            reason: "JWT_SECRET doit être défini et contenir au moins 32 caractères."
        )
    }

    await app.jwt.keys.add(
        hmac: HMACKey(from: jwtSecret),
        digestAlgorithm: .sha256
    )

    app.passwords.use(.bcrypt)

    // Scripts
    app.asyncCommands.use(SeedAlimentsCommand(), as: "seed-aliments")
    app.asyncCommands.use(ClearAlimentsCommand(), as: "clear-aliments")
    app.asyncCommands.use(SeedDemoDataCommand(), as: "seed-demo-data")
    app.asyncCommands.use(ClearDemoDataCommand(), as: "clear-demo-data")

    // register routes
    try routes(app)
}
