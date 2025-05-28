import Factory
import SwiftUI

@MainActor
class MmsViewModel: ObservableObject {
    @Injected(\.uiConfiguration) private var uiConfiguration
    @Injected(\.userDefaults) private var userDefaults

    @Published var path = NavigationPath()
    @Published var isCsProcessing = false
    @Published var isLoggedIn = false
    @AppStorage("locale") private var localeIdentifier: String?

    var isAutoUpdateEnabled: Bool {
        uiConfiguration.enableAutoUpdate
    }

    func login() async {
        isLoggedIn = true
        path = .init()
    }

    func logout() async {
        isLoggedIn = false
        path = .init()
    }

    func setLocaleSimplifiedChinese() {
        localeIdentifier = "zh_Hans"
    }

    func setLocaleEnglish() {
        localeIdentifier = "en_US"
    }
}
