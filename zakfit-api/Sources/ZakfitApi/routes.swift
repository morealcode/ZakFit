import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "It works!"
    }

    app.get("hello") { req async -> String in
        "Hello, world!"
    }

    try app.register(collection: AuthController())
    try app.register(collection: ProfileController())
    try app.register(collection: ObjectifController())
    try app.register(collection: AlimentController())
    try app.register(collection: RepasController())
    try app.register(collection: ActiviteController())
    try app.register(collection: TableauDeBordController())
}
