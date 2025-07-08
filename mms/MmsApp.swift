import Factory
import shared
import SimpleToast
import SwiftUI
import Theming

struct MmsApp: App {
    private static let SimplifiedChinese = "zh_Hans"
    private static let English = "en_US"
    @StateObject var mmsViewModel = MmsViewModel()
    @State private var isWelcomed = false
    @State var myThemeManager: ThemeManager = .init(initialTheme: .default)
    @AppStorage(UserDefaults.playerLocale) private var localeString: String = SupportLocaleCompanion().list().first!.cultureCode
    @AppStorage("forceChinese") private var isForceChinese: Bool = false
    @Injected(\.userDefaults) var userDefaults
    @Injected(\.asyncImageCookieManager) var asyncImageCookieManager

    var body: some Scene {
        WindowGroup {
            if isWelcomed {
                ContentView()
                    .task { try? await asyncImageCookieManager.syncCookies() }
                    .preferredColorScheme(.dark)
                    .foregroundStyle(.textPrimary)
                    .tint(.primaryDefault)

            } else {
                WelcomeScreen {
                    isWelcomed = true
                }
                .preferredColorScheme(.dark)
            }
        }
        .withThemeManager(themeManager: myThemeManager)
        .environmentObject(mmsViewModel)
        .environment(\.locale, Locale(identifier: displayLocale()))
        .environment(\.font, .system(size: 16))
        .defaultAppStorage(userDefaults)
    }

    func displayLocale() -> String {
        if isForceChinese { MmsApp.SimplifiedChinese } else { localeString }
    }
}
