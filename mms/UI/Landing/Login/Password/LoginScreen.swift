import Foundation
import SwiftUI

struct LoginScreen: View {
    @Environment(\.navigator) var navigator
    @EnvironmentObject var vm: MmsViewModel
    @Environment(\.showToast) var showToast

    var body: some View {
        LandingViewScaffold(navItem: .empty(), items: getNavigationItems()) {
            VStack {
                Image(systemName: "globe")
                    .imageScale(.large)
                    .foregroundStyle(.tint)
                Text("Hello, world!")
                    .foregroundStyle(.themeColor(for: .primaryLabel))

                Button("Test") {
                    Task {
                        await vm.login()
                    }
                }

                Button("set Chinese") {
                    vm.setLocaleSimplifiedChinese()
                }

                Button("set English") {
                    vm.setLocaleEnglish()
                }

                Button("show toast test") {
                    showToast(toastItem: .init(text: "test"))
                }
                Button("Reset Password") {
                    navigator.append(ResetPasswordStep1Route.Destination())
                }
            }
        }
    }

    private func getNavigationItems() -> [ItemViews] {
        [
            vm.isAutoUpdateEnabled ? nil : manuelUpdate(),
            .cs(),
            register(),
        ].compactMap { $0 }
    }

    private func manuelUpdate() -> ItemViews {
        .custom(NavigationItem<AnyView>("update_title", action: { /* startManuelUpdate() */ }))
    }

    private func register() -> ItemViews {
        .custom(NavigationItem<AnyView>("common_register", action: { navigator.append(RegisterStep1View.Destination()) }))
    }
}
