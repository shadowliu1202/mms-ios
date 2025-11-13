import Combine
import Factory
import shared
import SwiftUI

enum MaintananceStatus {
    case all
    case until(time: KInstant)
    case available
}

@Observable
class NavigationViewModel: EventPublisher<NavigationViewModel.Event> {
    enum Event {}
    @ObservationIgnored @Injected(\.contextConfiguration) private var contextConfiguration
    @ObservationIgnored @Injected(\.playerAdapter) private var playerAdapter
    @ObservationIgnored @Injected(\.portalAdapter) private var portalAdapter
    @ObservationIgnored @Injected(\.loginStateAdapter) private var loginStateAdapter
    private var cancellables = Set<AnyCancellable>()

    var state: State = .init()

    struct State {
        var playerInfo: MemberProfile? = nil
        var portalStatus: Portal.Maintenance? = nil
        var isProcessing: Bool = false

        func productStatus(type: ProductType) -> MaintananceStatus {
            guard let status = portalStatus else { return .available }
            switch onEnum(of: status) {
            case .allPortal:
                return .all
            case let .product(status):
                guard let maintainUntil = status.getMaintenanceTime(productType: type) else { return .available }
                return .until(time: maintainUntil)
            }
        }
    }

    override init() {
        super.init()
        refreshMenu()
        loginStateAdapter.observeLogin()
            .sink { [weak self] identity in
                self?.state.playerInfo = if let identity = identity as? PlayerIdentity.Member { identity.profile } else { nil }
            }
            .store(in: &cancellables)
    }

    func refreshMenu() {
        Task { @MainActor in
            do {
                async let playerBalance = playerAdapter.getBalance().balance
                async let portal = portalAdapter.getPortalStatus()
                await state = try .init(portalStatus: portal)
            } catch {
                publisher = .error(error)
            }
        }
    }
}
