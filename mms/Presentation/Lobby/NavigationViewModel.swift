import Factory
import shared
import SwiftUI

class NavigationViewModel: ComposeObservableObject<OtpLoginStep2.Event> {
    @Injected(\.contextConfiguration) private var contextConfiguration
    @Injected(\.playerAdapter) private var playerAdapter
    @Injected(\.portalAdapter) private var portalAdapter

    @Published var state: State = .init()

    struct State {
        var playerBalance: AccountCurrency = .zero
        var playerInfo: PlayerInfo? = nil
        var isProcessing: Bool = false
    }

    override init() {
        super.init()
        refreshMenu()
    }

    func refreshMenu() {
        Task { @MainActor in
            do {
                state.playerBalance = try await playerAdapter.getBalance().balance
                state.playerInfo = try await playerAdapter.getInformation()
            } catch {
                print("error : \(error)")
            }
        }
    }

    func refreshPlayerBalance() {
        Task { @MainActor in
            state.playerBalance = try await playerAdapter.getBalance().balance
        }
    }
}
