import Foundation
import KMPNativeCoroutinesAsync
import shared

final class LobbyAdapter {
    private let appService: LobbyAppService

    init(brandModule: BrandModule) {
        appService = brandModule.lobby()
    }
    
    
    func getLobbyShortcuts() async throws -> LobbyShortcuts {
        try await asyncFunction(for: appService.getLobbyShortcuts())
    }
}
