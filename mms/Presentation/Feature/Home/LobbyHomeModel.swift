import Factory
import Foundation
import shared

@Observable
class LobbyHomeModel: EventPublisher<LobbyHomeModel.Event> {
    enum Event {}

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.lobbyAdapter) private var lobbyAdapter

    var lobbyShortcuts: LobbyShortcuts?

    func initialize() async {
        do {
            lobbyShortcuts = try await lobbyAdapter.getLobbyShortcuts()
        } catch {
            publisher = .error(error)
        }
    }
}
