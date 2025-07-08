import KMPNativeCoroutinesAsync
import shared

class PlayerAdapter {
    private let playerService: PlayerAppService

    init(playerService: PlayerAppService) {
        self.playerService = playerService
    }

    func getBalance() async throws -> PlayerBalance {
        try await asyncFunction(for: playerService.getBalance())
    }

    func getInformation() async throws -> PlayerInfo {
        try await asyncFunction(for: playerService.getInformation())
    }
}
