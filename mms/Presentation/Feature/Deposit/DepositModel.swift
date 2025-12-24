import Factory
import Foundation
import shared

@Observable
class DepositModel: EventPublisher<DepositModel.Event> {
    enum Event {}

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.depositAdapter) private var depositAdapter
    @ObservationIgnored @Injected(\.portalAdapter) private var portalAdapter

    var depositLobby: DepositDto.Lobby?
    var averageTime: Duration?

    func initialize() {
        asyncScheduler.create { [unowned self] in
            depositLobby = try? await depositAdapter.getLobbyData()
        }
        asyncScheduler.create { [unowned self] in
            averageTime = try? await .fromKotlinDuration(portalAdapter.getPlatformInfo().depositAverageTime)
        }
    }
}
