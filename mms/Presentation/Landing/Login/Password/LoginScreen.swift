import Factory
import Foundation
import SwiftUI
import Theming

struct LoginScreen: View {
    @Injected(\.uiConfiguration) private var uiConfiguration
    @Environment(\.navigator) var navigator
    @EnvironmentObject var vm: MmsViewModel
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @StateObject var loginViewModel = LoginViewModel()
    @State private var alertServiceDown: Bool = false

    var body: some View {
        LandingViewScaffold(navItem: .empty(), items: getNavigationItems()) {
            ZStack(alignment: .topLeading) {
                if uiConfiguration.showForceChinese { forceChinese() }
                LoginView(
                    state: $loginViewModel.state,
                    onLoginClicked: { loginViewModel.login() },
                    onResetPasswordClicked: { navigator.append(ResetPasswordStep1Route.Destination()) },
                    onOtpLoginClicked: { navigator.append(OtpLoginScreen.Destination()) }
                )
                .registerOtpLoginDestination()
                .resetPasswordDestination()
                .onConsume(loginViewModel, handleError) { event in
                    switch event {
                    case .loginSuccess:
                        withAnimation {
                            vm.login()
                        }
                    case .serviceDown:
                        alertServiceDown = true
                    }
                }
                .mmsDialog(
                    isPresented: alertServiceDown,
                    title: "common_tip_cn_down_title_warm",
                    content: "common_cn_service_down",
                    confirmAction: .init(
                        text: "common_cn_down_confirm",
                        onTrigger: { alertServiceDown = false }
                    )
                )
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

extension LoginScreen {
    @ViewBuilder
    private func forceChinese() -> some View {
        HStack {
            Circle()
                .fill(vm.localeIdentifier == MmsViewModel.SimplifiedChinese ? Color.green : Color.red)
                .frame(width: 8, height: 8)
            Spacer().frame(width: 8)
            Text("切換中文")
                .foregroundColor(.white)
        }
        .padding(.horizontal, 30)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onTapGesture { vm.toggleForceChinese() }
        .zIndex(1)
    }
}
