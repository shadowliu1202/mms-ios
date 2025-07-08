import Combine
import Factory
import shared
import SwiftUI

@MainActor
class MmsViewModel: ObservableObject {
    @ObservationIgnored @Injected(\.uiConfiguration) private var uiConfiguration
    @ObservationIgnored @Injected(\.userDefaults) private var userDefaults
    @ObservationIgnored @Injected(\.loginStateAdapter) private var loginStateAdapter
    @ObservationIgnored @Injected(\.asyncImageCookieManager) private var asyncImageCookieManager
    @Published var isCsProcessing = false
    @Published var isLoggedIn = false
    @AppStorage("forceChinese") private(set) var isForceChinese: Bool = false
    private var cancellables = Set<AnyCancellable>()

    init() {
        loginStateAdapter.isLogin()
            .receive(on: DispatchQueue.main)
            .first()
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
        isLoggedIn = true
    }

    func logout() {
        Task { @MainActor in
            do {
                try await loginStateAdapter.logout()
                asyncImageCookieManager.clearCookies()
                isLoggedIn = false // should put in Task to trigger animation
            } catch {
                print("\(error)")
            }
        }
    }

    func toggleForceChinese() {
        isForceChinese = !isForceChinese
    }
}
