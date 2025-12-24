import Factory
import shared
import SimpleToast
import SwiftUI
import Theming

struct MmsApp: App {
    @State var mmsViewModel = MmsViewModel()
    @State private var isWelcomed = false
    @State var myThemeManager: ThemeManager = .init(initialTheme: .default)
    @Injected(\.userDefaults) var userDefaults
    @Injected(\.asyncImageCookieManager) var asyncImageCookieManager
    @Injected(\.networkMonitor) var networkMonitor
    @Injected(\.networkConfig) var networkConfig
    @Injected(\.calendar) var calendar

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
        .environment(\.calendar, calendar)
        .environment(\.host, networkConfig.host)
        .defaultAppStorage(userDefaults)
    }
}
