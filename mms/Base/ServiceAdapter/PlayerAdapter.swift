import KMPNativeCoroutinesAsync
import shared

class PlayerAdapter {
    private let playerService: PlayerAppService

    init(playerService: PlayerAppService) {
        self.playerService = playerService
    }

    func getBalance() async throws -> WalletBalance {
        try await asyncFunction(for: playerService.getBalance())
    }
}
