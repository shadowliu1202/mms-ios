import SwiftUI
import Theming

extension View {
    func resetNewPasswordDestination() -> some View {
        navigationDestination(for: ResetNewPasswordView.Destination.self) { _ in
            ResetNewPasswordView()
        }
    }
}

struct ResetNewPasswordView: View {
    struct Destination: Hashable {}
    @Environment(\.navigator) var navigator
    @Environment(\.handleError) var handleError

    @State private var model = ResetNewPasswordModel()
    @Environment(MmsViewModel.self) var vm

    var body: some View {
        ResetNewPasswordContent(
            onBack: { navigator.popBack(2) },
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
                        action: { navigator.popBack(3) }
                    )
                )
            case .success:
                navigator.append(
                    ResultView.Destination(
                        image: .success,
                        title: "accinfo_success_title",
                        message: "accinfo_success_content",
                        action: {
                            vm.logout()
                            navigator.popToRoot()
                        }
                    )
                )
            }
        }
    }
}

private struct ResetNewPasswordContent: View {
    private enum Fields: Hashable {
        case password, confirmPassword
    }

    @FocusState private var focusState: Fields?
    @State private var isPasswordVisible = false
    @State private var isConfirmPasswordVisible = false
    @State private var isConfirmLeavingShown: Bool = false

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

                Button { onSubmit(password!) }
                    label: {
                        Text("common_setup")
                            .themeFont(.title3)
                            .bold()
                            .padding(12)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.gradient())
                    .disabled(!isSubmitEnabled())
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(.horizontal, 32)
        }
        .topBar(leadingView: {
            NavigationButton(imageResource: .chevronLeft) { isConfirmLeavingShown = true }
        })
        .confirmationDialog(
            "common_confirm_leaving_title",
            isPresented: $isConfirmLeavingShown,
            titleVisibility: .visible
        ) {
            Button("common_leave", role: .destructive) { onBack() }
        } message: {
            Text("common_confirm_leaving_description")
        }
    }

    private func isSubmitEnabled() -> Bool {
        verification.contains(.valid) && confirmVerification == .valid
    }
}

#Preview {
    ResetNewPasswordContent(
        onBack: {},
        onSubmit: { _ in }
    )
    .environment(\.theme, .default)
}
