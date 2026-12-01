import Foundation
import Vapor

struct EnregistrerObjectifRequestDTO: Content {
    let type: TypeObjectif
    let valeurCible: Decimal
    let unite: UniteObjectif
}

struct ObjectifResponseDTO: Content {
    let id: UUID
    let type: TypeObjectif
    let valeurCible: Decimal
    let unite: UniteObjectif
}