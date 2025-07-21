import Combine
import Factory
import shared
import SwiftUI

@MainActor
class MmsViewModel: ComposeObservableObject<MmsViewModel.Event> {
    enum Event {
        case restrictedArea, maintenance(Duration), cdnError, normal
    }

    @ObservationIgnored @Injected(\.uiConfiguration) private var uiConfiguration
    @ObservationIgnored @Injected(\.userDefaults) private var userDefaults
    @ObservationIgnored @Injected(\.loginStateAdapter) private var loginStateAdapter
    @ObservationIgnored @Injected(\.portalAdapter) private var portalAdapter
    @ObservationIgnored @Injected(\.asyncImageCookieManager) private var asyncImageCookieManager
    @Published var isCsProcessing = false
    @Published var isLoggedIn = false
    @Published var isLoginReady = false

    @AppStorage("forceChinese") private(set) var isForceChinese: Bool = false
    private var cancellables = Set<AnyCancellable>()

    override init() {
        super.init()
        Task { @MainActor in
            isLoginReady = try await loginStateAdapter.isLogin()
        }
        loginStateAdapter.observeLogin()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoggedIn in
                self?.isLoggedIn = isLoggedIn
            }
            .store(in: &cancellables)
    }

    var isAutoUpdateEnabled: Bool {
        uiConfiguration.enableAutoUpdate
    }

    func login(playerLocale: SupportLocale) {
        userDefaults.set(playerLocale.cultureCode, forKey: UserDefaults.playerLocale)
        isLoginReady = true
    }

    func logout() {
        Task { @MainActor in
            do {
                asyncImageCookieManager.clearCookies()
                try await loginStateAdapter.logout()
                isLoginReady = false // should put in Task to trigger animation
            } catch {
                print("\(error)")
            }
        }
    }

    func toggleForceChinese() {
        isForceChinese = !isForceChinese
    }
}
