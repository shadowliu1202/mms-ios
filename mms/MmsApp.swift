import Factory
import shared
import SimpleToast
import SwiftUI
import Theming

struct MmsApp: App {
    @StateObject var mmsViewModel = MmsViewModel()
    @State private var isWelcomed = false
    @State var myThemeManager: ThemeManager = .init(initialTheme: .default)
    @AppStorage("locale") private var localeString: String = SupportLocaleCompanion().list().first!.cultureCode
    @Injected(\.userDefaults) var userDefaults

    var body: some Scene {
        WindowGroup {
            if isWelcomed {
                ContentView()
                    .preferredColorScheme(.dark)
                    .foregroundStyle(.textPrimary)
                    .tint(.primaryDefault)

            } else {
                WelcomeScreen {
                    isWelcomed = true
                }
            }
        }
        .withThemeManager(themeManager: myThemeManager)
        .environmentObject(mmsViewModel)
        .environment(\.locale, Locale(identifier: localeString))
        .environment(\.font, .system(size: 16))
        .defaultAppStorage(userDefaults)
    }
}
