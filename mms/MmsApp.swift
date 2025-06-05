import Factory
import shared
import SimpleToast
import SwiftUI
import Theming

struct MmsApp: App {
    @State var myThemeManager: ThemeManager = .init(initialTheme: .default)
    @AppStorage("locale") private var localeString: String = SupportLocaleCompanion().list().first!.cultureCode
    @StateObject var mmsViewModel = MmsViewModel()
    @Injected(\.networkConfig) var networkConfig
    @Injected(\.userDefaults) var userDefaults
    @State private var toastItem: ToastItem?

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $mmsViewModel.path) {
                ContentView()
            }
            .environmentObject(mmsViewModel)
            .environment(\.isCsProcessing, $mmsViewModel.isCsProcessing)
            .environment(\.locale, Locale(identifier: localeString))
            .environment(\.font, .system(size: 16))
            .foregroundStyle(.textPrimary)
            .tint(.primaryDefault)
            .onShowToast { toastItem = $0 }
            .simpleToast(
                item: $toastItem,
                options: .init(
                    alignment: .bottom,
                    hideAfter: 2,
                    modifierType: .slide
                ),
                content: { ToastView(item: $0) }
            )
            .onNavigator(
                { mmsViewModel.path.append($0) },
                { mmsViewModel.path.removeLast(mmsViewModel.path.count) }
            )
            .preferredColorScheme(.dark)
            .defaultAppStorage(userDefaults)
        }
        .withThemeManager(themeManager: myThemeManager)
    }
}
