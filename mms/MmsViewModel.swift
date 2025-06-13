import Combine
import Factory
import SwiftUI

@MainActor
class MmsViewModel: ObservableObject {
    static let SimplifiedChinese = "zh_Hans"
    static let English = "en_US"
    @ObservationIgnored @Injected(\.uiConfiguration) private var uiConfiguration
    @ObservationIgnored @Injected(\.userDefaults) private var userDefaults
    @ObservationIgnored @Injected(\.loginStateAdapter) private var loginStateAdapter
    @Published var path = NavigationPath()
    @Published var isCsProcessing = false
    @Published var isLoggedIn = false
    @AppStorage("locale") private(set) var localeIdentifier: String?
    private var cancellables = Set<AnyCancellable>()

    init() {
        loginStateAdapter.isLogin()
            .receive(on: DispatchQueue.main)
            .first()
            .sink { [weak self] isLoggedIn in
                print("Test loginStateAdapter isLoggedIn: \(isLoggedIn)")
                self?.isLoggedIn = isLoggedIn
            }
            .store(in: &cancellables)
    }

    var isAutoUpdateEnabled: Bool {
        uiConfiguration.enableAutoUpdate
    }

    func login() {
        isLoggedIn = true
    }

    func logout() {
        Task { @MainActor in
            do {
                try await loginStateAdapter.logout()
                isLoggedIn = false // should put in Task to trigger animation
            } catch {
                print("\(error)")
            }
        }
    }

    func setLocaleSimplifiedChinese() {
        localeIdentifier = MmsViewModel.SimplifiedChinese
    }

    func setLocaleEnglish() {
        localeIdentifier = MmsViewModel.English
    }

    func toggleForceChinese() {
        if localeIdentifier == MmsViewModel.SimplifiedChinese { localeIdentifier = MmsViewModel.English } else { localeIdentifier = MmsViewModel.SimplifiedChinese }
    }
}
