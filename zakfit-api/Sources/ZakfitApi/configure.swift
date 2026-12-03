import Foundation
import NIOSSL
import Fluent
import FluentMySQLDriver
import JWT
import Vapor

/// configures your application
func configure(_ app: Application) async throws {
    // serve files from /Public folder
    app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))

    app.databases.use(DatabaseConfigurationFactory.mysql(
        hostname: Environment.get("DATABASE_HOST") ?? "localhost",
        port: Environment.get("DATABASE_PORT").flatMap(Int.init(_:)) ?? MySQLConfiguration.ianaPortNumber,
        username: Environment.get("DATABASE_USERNAME") ?? "root",
        password: Environment.get("DATABASE_PASSWORD") ?? "",
        database: Environment.get("DATABASE_NAME") ?? "zakfit"
    ), as: .mysql)

    // migrations
    app.migrations.add(CreateUtilisateur())
    app.migrations.add(CreateAliment())
    app.migrations.add(CreateRepas())
    app.migrations.add(CreateActivite())
    app.migrations.add(CreateObjectif())
    app.migrations.add(CreateLigneRepas())

    // JWT
    guard let jwtSecret = Environment.get("JWT_SECRET"),
      jwtSecret.utf8.count >= 32 else {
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
