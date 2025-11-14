import SwiftUI

extension View {
    func loginEntry() -> some View {
        modifier(LoginEntryModifier())
    }
}

private struct LoginEntryModifier: ViewModifier {
    @State private var isLoginShow = false
    func body(content: Content) -> some View {
        content
            .onStartLogin { isLoginShow = true }
            .adaptiveSheet(isPresented: $isLoginShow) {
                LoginFlow(onDismiss: { isLoginShow = false })
                    .interactiveDismissDisabled()
                    .presentationDragIndicator(.hidden)
                    .presentationCornerRadius(24)
            }
    }
}

private struct LoginFlow: View {
    private enum LoginScreen: Equatable {
        case passwordLogin, otpLogin, otpVerification(identity: String), verificationFailed
    }

    @State private var currentScreen: LoginScreen = .passwordLogin
    @Environment(\.navigator) private var navigator

    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            switch currentScreen {
            case .passwordLogin:
                PasswordLoginView(
                    onNavToOtpLogin: {
                        withAnimation(.easeInOut) { currentScreen = .otpLogin }
                    },
                    onNavToForgetPassword: {
                        onDismiss()
                        navigator.append(ForgetPasswordRequestView.Destination())
                    }
                )
                .transition(.opacity)

            case .otpLogin:
                OtpLoginView(
                    onBack: {
                        withAnimation(.easeInOut) { currentScreen = .passwordLogin }
                    },
                    onDismiss: {
                        onDismiss()
                    },
                    navToVerification: { identity in
                        withAnimation(.easeInOut) { currentScreen = .otpVerification(identity: identity) }
                    }
                )
                .transition(.opacity)

            case let .otpVerification(identity):
                OtpLoginVerificationView(
                    identity: identity,
                    onBack: { withAnimation(.easeInOut) { currentScreen = .otpLogin }},
                    onClose: { onDismiss() },
                    onFailed: { currentScreen = .verificationFailed }
                )
                .transition(.opacity)

            case .verificationFailed:
                OtpLoginVerificationFailureView(onDismiss: { onDismiss() })
            }
        }
        .animation(.easeInOut, value: currentScreen)
    }
}
