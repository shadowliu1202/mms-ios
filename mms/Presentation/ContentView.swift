import Factory
import KMPNativeCoroutinesAsync
import shared
import SwiftUI

struct ContentView: View {
    @Environment(MmsViewModel.self) var mmsViewModel
    @State private var toastItem: ToastItem?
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
        .environment(\.balance, mmsViewModel.balance)
        .bindCustomerServiceManager()
        .bindOutOfServiceManager()
        .onChange(of: mmsViewModel.isLoggedIn) { oldValue, newValue in if oldValue, !newValue { mmsViewModel.logout() } }
        .onHandleError { handleError($0) }
        .onNavigator({ path.append($0) }, { path.removeLast(path.count) }, { path.removeLast($0) })
        .onShowToast { item in
            toastManager.show(
                position: .top(adaptForDynamicIsland: false),
                backgroundColor: .black,
                duration: .long,
                closeOnGesture: true
            ) {
                HStack {
                    Image(.SBK)
                    Text(item.text)
                }
                .foregroundStyle(.white)
                .padding(16)
            }
        }
        .onBackToHome {
            withAnimation {
                selectedNavigationItem = .home
                path.removeLast(path.count)
            }
        }
        .onConfig(config: mmsViewModel.contextConfiguration)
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
                case .illegalKycState, .requiredTermsAgreement:
                    break
                }
            default:
                toastManager.show(
                    position: .top(adaptForDynamicIsland: false),
                    backgroundColor: .black,
                    duration: .long,
                    closeOnGesture: true
                ) {
                    HStack {
                        Image(.SBK)
                        Text(kotlinException.message ?? "")
                    }
                    .foregroundStyle(.white)
                    .padding(16)
                }
            }
        } else {
            toastManager.show(
                position: .top(adaptForDynamicIsland: false),
                backgroundColor: .black,
                duration: .long,
                closeOnGesture: true
            ) {
                HStack {
                    Image(.SBK)
                    Text(error.localizedDescription)
                }
                .foregroundStyle(.white)
                .padding(16)
            }
        }
    }
}
