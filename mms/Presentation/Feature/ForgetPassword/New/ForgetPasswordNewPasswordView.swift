import SwiftUI
import Theming

extension View {
    func forgetPasswordNewPasswordDestination() -> some View {
        navigationDestination(for: ForgetPasswordNewPasswordView.Destination.self) { _ in
            ForgetPasswordNewPasswordView()
        }
    }
}

struct ForgetPasswordNewPasswordView: View {
    struct Destination: Hashable {}
    @Environment(\.navigator) var navigator
    @Environment(\.handleError) var handleError

    @State private var model = ForgetPasswordNewPasswordModel()
    var body: some View {
        ForgetPasswordNewPasswordContent(
            onBack: { navigator.popBack() },
            onSubmit: { model.changePassword(password: $0) }
        )
        .onConsume(model, handleError) { event in
            switch event {
            case .failure:
                navigator.append(
                    ResultView.Destination(
                        image: .failure,
                        title: "common_security_error",
                        message: "common_warning_rapid_operation",
                        action: { navigator.popToRoot() }
                    )
                )
            case .success:
                navigator.append(
                    ResultView.Destination(
                        image: .success,
                        title: "accinfo_success_title",
                        message: "accinfo_success_content",
                        action: { navigator.popToRoot() }
                    )
                )
            }
        }
    }
}

private struct ForgetPasswordNewPasswordContent: View {
    private enum Fields: Hashable {
        case password, confirmPassword
    }

    @FocusState private var focusState: Fields?
    
    @State private var isPasswordVisible = false
    @State private var isConfirmPasswordVisible = false
    @State var password: String?
    @State var verification: [PasswordValidator.Verification] = []
    @State var confirmPassword: String?
    @State var confirmVerification: PasswordValidator.ConfirmVerification?
    
    let onBack: () -> Void
    let onSubmit: (String) -> Void

    var body: some View {
        Scaffold {
            VStack(spacing: 0) {
                Image(.forgetPassword)
                Spacer().height(12)
                Text("accinfo_setup_password")
                    .themeFont(.title2)
                    .bold()
                Spacer().height(32)

                PasswordTextField(
                    password: $password,
                    verification: verification
                )
                .focused($focusState, equals: .password)
                .submitLabel(.next)
                .onSubmit { focusState = .confirmPassword }
                .onChange(of: password) {
                    verification = PasswordValidator.verify(password)
                    confirmVerification = PasswordValidator.validateMatch(password, confirmPassword)
                }


                Spacer().height(16)
                
                ConfirmPasswordTextField(
                    confirmPassword: $confirmPassword,
                    verification: confirmVerification
                )
                .focused($focusState, equals: .confirmPassword)
                .submitLabel(.next)
                .onSubmit { if isSubmitEnabled() { onSubmit(password!) } }
                .onChange(of: confirmPassword) { confirmVerification = PasswordValidator.validateMatch(password, confirmPassword) }

                Spacer().height(16)

                Button {
                    onSubmit(password!)
                }
                label: {
                    Text("common_setup")
                        .themeFont(.title3)
                        .bold()
                        .padding(12)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.gradient())
                .disabled(isSubmitEnabled())
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(.horizontal, 32)
        }
        .topBar(leadingView: {
            NavigationButton(imageResource: .chevronLeft) { onBack() }
        })
    }
    
    private func isSubmitEnabled() -> Bool {
        verification.contains(.valid) && confirmVerification == .valid
    }
}

#Preview {
    ForgetPasswordNewPasswordContent(
        onBack: {},
        onSubmit: { _ in }
    )
    .environment(\.theme, .default)
}
