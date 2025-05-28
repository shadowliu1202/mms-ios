import Factory
import shared
import SimpleToast
import SwiftUI

@main
struct MmsApp: App {
    @AppStorage("locale") private var localeString: String = SupportLocaleCompanion().list().first!.cultureCode
    @StateObject var mmsViewModel = MmsViewModel()
    @Injected(\.networkConfig) var networkConfig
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
                )
            ) {
                if let item = toastItem {
                    ToastView(item: item)
                }
            }
            .onNavigator(
                { mmsViewModel.path.append($0) },
                { mmsViewModel.path.removeLast(mmsViewModel.path.count) }
            )
        }
    }
}
