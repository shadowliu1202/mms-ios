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
            password: $model.password,
            passwordVerification: model.passwordVerification,
            confirmPassword: $model.confirmPassword,
            confirmPasswordVerification: model.confirmPasswordVerification,
            onBack: { navigator.popBack() },
            onSubmit: { model.changePassword(password: $0) }
        )
        .onConsume(model, handleError) { event in
            switch event {
            case .failure:
                navigator.append(
                    ResultView.Destination(
                        image: .failure,
                        title: "Security Verification Failed",
                        message: "Your attempt frequency is too much and you have not entered the correct information."
                    )
                )
            case .success:
                navigator.append(
                    ResultView.Destination(
                        image: .success,
                        title: "Reset Password Successfully",
                        message: "Your password has been reset. Please login again using the new password."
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

    @Binding var password: String?
    let passwordVerification: ForgetPasswordNewPasswordModel.PasswordVerification?
    @Binding var confirmPassword: String?
    let confirmPasswordVerification: ForgetPasswordNewPasswordModel.PasswordConfirmVerification?
    let onBack: () -> Void
    let onSubmit: (String) -> Void

    var body: some View {
        Scaffold {
            VStack(spacing: 0) {
                Image(.forgetPassword)
                Spacer().height(12)
                Text("Set Up New Password")
                    .themeFont(.title2)
                    .bold()
                Spacer().height(32)

                Group {
                    if isPasswordVisible {
                        TextField("", text: $password ?? "")
                    } else {
                        SecureField("", text: $password ?? "")
                    }
                }
                .textContentType(.newPassword)
                .focused($focusState, equals: .password)
                .submitLabel(.next)
                .onSubmit { focusState = .confirmPassword }
                .textFieldStyle(
                    OutlinedTextFieldStyle(
                        title: "Password",
                        text: password ?? "",
                        hasError: passwordVerification != nil && passwordVerification != .valid,
                        trailingView: Button {
                            withAnimation {
                                isPasswordVisible.toggle()
                            }
                        } label: {
                            Image(isPasswordVisible ? .eyeOpen : .eyeClose)
                                .renderingMode(.template)
                                .foregroundStyle(.themeColor(for: .textPrimary))
                        }
                    )
                )
                .textFieldPopover(
                    shouldDisplayHint: true,
                    textContent: password,
                    backgroundColor: .themeColor(for: .hintBackground),
                    hintContent: { passwordVerificationContent(verification: passwordVerification) }
                )

                Spacer().height(16)
                Group {
                    if isConfirmPasswordVisible {
                        TextField("", text: $confirmPassword ?? "")
                    } else {
                        SecureField("", text: $confirmPassword ?? "")
                    }
                }
                .textContentType(.newPassword)
                .focused($focusState, equals: .confirmPassword)
                .submitLabel(.next)
                .onSubmit {}
                .textFieldStyle(
                    OutlinedTextFieldStyle(
                        title: "Confirm Password",
                        text: confirmPassword ?? "",
                        hasError: confirmPasswordVerification != nil && confirmPasswordVerification != .valid,
                        trailingView: Button {
                            withAnimation {
                                isConfirmPasswordVisible.toggle()
                            }
                        } label: {
                            Image(isConfirmPasswordVisible ? .eyeOpen : .eyeClose)
                                .renderingMode(.template)
                                .foregroundStyle(.themeColor(for: .textPrimary))
                        }
                    )
                )
                .textFieldPopover(
                    shouldDisplayHint: confirmPasswordVerification != .valid,
                    textContent: confirmPassword,
                    backgroundColor: .themeColor(for: .statusFailed),
                    hintContent: {
                        Group {
                            switch confirmPasswordVerification {
                            case .empty:
                                Text("This field is required.")
                            case .notEqual:
                                Text("Both Password entries are not the same.")
                            case .valid, nil:
                                EmptyView()
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .foregroundStyle(.themeColor(for: .onStatusFailed))
                    }
                )
                Spacer().height(16)

                Button {
                    onSubmit(password!)
                }
                label: {
                    Text("Set Up")
                        .themeFont(.title3)
                        .bold()
                        .padding(12)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.gradient())
                .disabled(passwordVerification != .valid || confirmPasswordVerification != .valid)
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(.horizontal, 32)
        }
        .topBar(leadingView: {
            NavigationButton(imageResource: .chevronLeft) { onBack() }
        })
    }

    @ViewBuilder
    private func passwordVerificationContent(verification: ForgetPasswordNewPasswordModel.PasswordVerification?) -> some View {
        Group {
            VStack(alignment: .leading) {
                Text("Password Requirements")
                    .themeFont(.headline)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))

                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top) {
                        Text(verbatim: "\u{2022}")
                        Text("Must be 6–12 characters long, using a combination of letters and numbers.")
                            .lineLimit(2, reservesSpace: true)
                    }
                    HStack(alignment: .top) {
                        Text(verbatim: "\u{2022}")
                        Text("Cannot contain the following symbols: #, $, %")
                    }
                }
                .themeFont(.callout)
                .foregroundStyle(passwordVerificationTextStyle(verification: verification))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func passwordVerificationTextStyle(verification: ForgetPasswordNewPasswordModel.PasswordVerification?) -> ThemeColorShapeStyle {
        switch verification {
        case .formatError:
            .themeColor(for: .statusFailed)
        case .valid:
            .themeColor(for: .statusSuccess)
        case .empty, nil:
            .themeColor(for: .textPrimary)
        }
    }
}

#Preview {
    ForgetPasswordNewPasswordContent(
        password: .constant(nil),
        passwordVerification: nil,
        confirmPassword: .constant(nil),
        confirmPasswordVerification: nil,
        onBack: {},
        onSubmit: { _ in }
    )
    .environment(\.theme, .default)
}
