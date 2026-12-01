import Fluent
import JWT
import Vapor

struct AlimentController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let protected = routes.grouped(
            SessionTokenDTO.authenticator(),
            SessionTokenDTO.guardMiddleware()
        )

        protected.get("api", "aliments", use: list)
    }

    private func list(req: Request) async throws -> [AlimentResponseDTO] {
        let query = try req.query.decode(RechercheAlimentQueryDTO.self)
        let alimentsQuery = Aliment.query(on: req.db).sort(\.$nom)

        if let recherche = query.recherche?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !recherche.isEmpty {
            alimentsQuery.filter(\.$nom ~~ recherche)
        }

        let aliments = try await alimentsQuery.limit(50).all()
        return try aliments.map { try makeResponse(for: $0) }
    }

    private func makeResponse(for aliment: Aliment) throws -> AlimentResponseDTO {
        AlimentResponseDTO(
            id: try aliment.requireID(),
            nom: aliment.nom,
            caloriesPour100g: aliment.caloriesPour100g,
            proteinesPour100g: aliment.proteinesPour100g,
            glucidesPour100g: aliment.glucidesPour100g,
            lipidesPour100g: aliment.lipidesPour100g
        )
    }
}