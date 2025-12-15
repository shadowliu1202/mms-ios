import Factory
import shared
import SimpleToast
import SwiftUI
import Theming

struct MmsApp: App {
    private static let SimplifiedChinese = "zh_Hans"
    private static let English = "en-us"
    @State var mmsViewModel = MmsViewModel()
    @State private var isWelcomed = false
    @State var myThemeManager: ThemeManager = .init(initialTheme: .default)
    @AppStorage(UserDefaults.playerLocale) private var localeString: String = MmsApp.English
    @AppStorage("forceChinese") private var isForceChinese: Bool = false
    @Injected(\.userDefaults) var userDefaults
    @Injected(\.asyncImageCookieManager) var asyncImageCookieManager
    @Injected(\.networkMonitor) var networkMonitor

    var body: some Scene {
        WindowGroup {
            Group {
                if isWelcomed {
                    ContentView()
                        .task { try? await asyncImageCookieManager.syncCookies() }
                } else {
                    WelcomeScreen {
                        isWelcomed = true
                    }
                }
            }
            .attachToastWindow()
            .foregroundStyle(.themeColor(for: .textPrimary))
            .themeFont(.body)
            .tint(.primaryDefault)
        }
        .withThemeManager(themeManager: myThemeManager)
        .environment(mmsViewModel)
        .environment(networkMonitor)
        .environment(\.locale, Locale(identifier: displayLocale()))
        .defaultAppStorage(userDefaults)
    }

    func displayLocale() -> String {
        if isForceChinese { MmsApp.SimplifiedChinese } else { localeString }
    }
}
