import Foundation
import JWT
import Vapor

struct SessionTokenDTO: Content, Authenticatable, JWTPayload {
    let expiration: ExpirationClaim
    let userId: UUID

    init(userId: UUID) {
        self.userId = userId
        self.expiration = ExpirationClaim(
            value: Date().addingTimeInterval(60 * 60 * 24)
        )
    }

    func verify(using algorithm: some JWTAlgorithm) throws {
        try expiration.verifyNotExpired()
    }
}