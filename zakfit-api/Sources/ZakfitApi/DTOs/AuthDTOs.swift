import Foundation
import Vapor

struct InscriptionRequestDTO: Content {
    let nom: String
    let prenom: String
    let email: String
    let motDePasse: String
}

struct ConnexionRequestDTO: Content {
    let email: String
    let motDePasse: String
}

struct UtilisateurPublicDTO: Content {
    let id: UUID
    let nom: String
    let prenom: String
    let email: String
}

struct AuthResponseDTO: Content {
    let token: String
    let utilisateur: UtilisateurPublicDTO
}