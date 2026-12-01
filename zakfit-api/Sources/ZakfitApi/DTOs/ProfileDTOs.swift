import Foundation
import Vapor

struct ModifierProfilRequestDTO: Content {
    var nom: String?
    var prenom: String?
    var email: String?
    var tailleCm: Decimal?
    var poidsKg: Decimal?

    var motDePasseActuel: String?
    var nouveauMotDePasse: String?
    var confirmationMotDePasse: String?
}

struct ProfilResponseDTO: Content {
    let id: UUID
    let nom: String
    let prenom: String
    let email: String
    let tailleCm: Decimal?
    let poidsKg: Decimal?
}

struct SupprimerCompteRequestDTO: Content {
    let motDePasseActuel: String
}