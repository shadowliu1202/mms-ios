import EnvironmentOverrides
import Factory
import KMPNativeCoroutinesAsync
import shared
import SwiftUI

struct ContentView: View {
    @Environment(MmsViewModel.self) var mmsViewModel
    @State private var isDrawerOpen = false
    @State var path = NavigationPath()
    @State private var selectedNavigationItem: RootDestination = .home
    @State private var isProfileTimeOutAlertShown: Bool = false
    @Injected(\.toastManager) var toastManager

    var body: some View {
        MmsNavigationStack(
            isDrawerOpen: $isDrawerOpen,
            selectedNavigationItem: $selectedNavigationItem,
            path: $path
        )
        .uiDebugTool()
        .environment(\.isLoggedIn, mmsViewModel.isLoggedIn)
        .environment(\.balance, mmsViewModel.balance)
        .onRefreshBalance { mmsViewModel.updateBalance() }
        .bindCustomerServiceManager()
        .bindOutOfServiceManager()
        .onChange(of: mmsViewModel.isLoggedIn) { oldValue, newValue in if oldValue, !newValue { mmsViewModel.logout() } }
        .onHandleError { handleError($0) }
        .onNavigator({ path.append($0) }, { path.removeLast(path.count) }, { path.removeLast($0) })
        .onShowToast { toastManager.show($0) }
        .onBackToHome {
            withAnimation {
                selectedNavigationItem = .home
                path.removeLast(path.count)
            }
        }
        .onConfig(config: mmsViewModel.contextConfiguration)
        .onBrandDateFormatter(config: mmsViewModel.contextConfiguration)
        .alert("accinfo_timeout_title", isPresented: $isProfileTimeOutAlertShown) {
            Button("common_confirm") {
                path.removeLast(path.count)
                selectedNavigationItem = .home
            }
        } message: {
            Text("accinfo_timeout_content")
        }
    }

    private func handleError(_ error: any Error) {
        let nsError = error as NSError

        if let kotlinException = nsError.kotlinException as? KotlinException {
            switch kotlinException {
            case let exception as UnauthorizedException:
                switch onEnum(of: exception) {
                case .accessDenied, .unknown:
                    mmsViewModel.logout()
                case .insufficientAccessPermissions:
                    isProfileTimeOutAlertShown = true
                case .illegalKycState, .requiredTermsAgreement, .passwordNotExpired:
                    break
                }
            default:
                toastManager.show(
                    .init(
                        image: .Status.failed,
                        content: LocalizedStringKey(kotlinException.message ?? ""),
                        type: .error,
                        position: .center
                    )
                )
            }
        } else {
            toastManager.show(
                .init(
                    image: .Status.failed,
                    content: LocalizedStringKey(error.localizedDescription),
                    type: .error,
                    position: .center
                )
            )
        }
    }
}

private extension View {
    func uiDebugTool() -> some View {
        modifier(UiDebugToolModifier())
    }
}

private struct UiDebugToolModifier: ViewModifier {
    @Injected(\.baseConfiguration) var baseConfiguration
    func body(content: Content) -> some View {
        if baseConfiguration.isDebug || baseConfiguration.environment == .qat {
            content
                .attachEnvironmentOverrides()
        } else {
            content
        }
    }
}
