import Factory
import shared
import SwiftUI

enum MaintananceStatus {
    case all
    case until(time: KInstant)
    case available
}

class NavigationViewModel: ComposeObservableObject<OtpLoginStep2.Event> {
    @Injected(\.contextConfiguration) private var contextConfiguration
    @Injected(\.playerAdapter) private var playerAdapter
    @Injected(\.portalAdapter) private var portalAdapter

    @Published var state: State = .init()

    struct State {
        var playerBalance: AccountCurrency = .zero
        var playerInfo: PlayerInfo? = nil
        var portalStatus: Portal.Maintenance? = nil
        var isProcessing: Bool = false

        func productStatus(type: ProductType) -> MaintananceStatus {
            guard let status = portalStatus else { return .available }
            switch onEnum(of: status) {
            case .allPortal(let duration):
                return .all
            case .product(let status):
                guard let maintainUntil = status.getMaintenanceTime(productType: type) else { return .available }
                return .until(time: maintainUntil)
            }
        }
    }

    override init() {
        super.init()
        refreshMenu()
    }

    func refreshMenu() {
        Task { @MainActor in 
            do {
                async let playerBalance = playerAdapter.getBalance().balance
                async let playerInfo = playerAdapter.getInformation()
                async let portal = portalAdapter.getPortalStatus()
                await state = try .init(playerBalance: playerBalance, playerInfo: playerInfo, portalStatus: portal)
            } catch {
                print("error : \(error)")
            }
        }
    }

    func refreshPlayerBalance() {
        Task {
            state.playerBalance = try await playerAdapter.getBalance().balance
        }
    }
}
