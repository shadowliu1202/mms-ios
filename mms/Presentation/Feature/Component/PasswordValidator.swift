import SwiftUI
import Theming

enum PasswordValidator {
    enum Verification {
        case empty
        case lengthError
        case missingCombo
        case invalidSymbols
        case valid
    }

    enum ConfirmVerification {
        case notEqual, valid
    }

    static func verify(_ password: String?) -> [Verification] {
        guard let password else { return [] }
        guard !password.isEmpty else { return [.empty] }

        var results: [Verification] = []

        let lengthRegex = /^.{6,12}$/
        if password.wholeMatch(of: lengthRegex) == nil {
            results.append(.lengthError)
        }

        let letterRegex = /[a-zA-Z]/
        let numberRegex = /[0-9]/

        let hasLetter = password.contains(letterRegex)
        let hasNumber = password.contains(numberRegex)

        if !(hasLetter && hasNumber) {
            results.append(.missingCombo)
        }

        let symbolRegex = /[#$%]/
        if password.contains(symbolRegex) {
            results.append(.invalidSymbols)
        }

        if results.isEmpty {
            return [.valid]
        } else {
            return results
        }
    }

    static func validateMatch(_ password: String?, _ confirmPassword: String?) -> ConfirmVerification? {
        guard let confirmPassword else { return nil }
        if confirmPassword != password { return .notEqual }
        return .valid
    }
}

struct PasswordTextField: View {
    @State private var isPasswordVisible = false
    @Binding var password: String?
    let verification: [PasswordValidator.Verification]

    var body: some View {
        Group {
            if isPasswordVisible {
                TextField("", text: $password ?? "")
            } else {
                SecureField("", text: $password ?? "")
            }
        }
        .textContentType(.newPassword)
        .textFieldStyle(
            OutlinedTextFieldStyle(
                title: "Password",
                text: password ?? "",
                hasError: !verification.isEmpty && !verification.contains(.valid),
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
            hintContent: { passwordVerificationContent(verification: verification) }
        )
    }

    @ViewBuilder
    private func passwordVerificationContent(verification: [PasswordValidator.Verification]) -> some View {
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
                    .foregroundStyle(firstTextStyle(verification))
                    HStack(alignment: .top) {
                        Text(verbatim: "\u{2022}")
                        Text("Cannot contain the following symbols: #, $, %")
                    }
                    .foregroundStyle(secondTextStyle(verification))
                }
                .themeFont(.callout)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func firstTextStyle(_ verification: [PasswordValidator.Verification]) -> ThemeColorShapeStyle {
        if verification.isEmpty || verification.contains(.empty) {
            .themeColor(for: .textPrimary)
        } else if verification.contains(.lengthError) || verification.contains(.missingCombo) {
            .themeColor(for: .statusFailed)
        } else {
            .themeColor(for: .statusSuccess)
        }
    }

    private func secondTextStyle(_ verification: [PasswordValidator.Verification]) -> ThemeColorShapeStyle {
        if verification.isEmpty || verification.contains(.empty) {
            .themeColor(for: .textPrimary)
        } else if verification.contains(.invalidSymbols) {
            .themeColor(for: .statusFailed)
        } else {
            .themeColor(for: .statusSuccess)
        }
    }
}

struct ConfirmPasswordTextField: View {
    @State private var isConfirmPasswordVisible = false

    @Binding var confirmPassword: String?
    let verification: PasswordValidator.ConfirmVerification?

    var body: some View {
        Group {
            if isConfirmPasswordVisible {
                TextField("", text: $confirmPassword ?? "")
            } else {
                SecureField("", text: $confirmPassword ?? "")
            }
        }
        .textContentType(.newPassword)
        .textFieldStyle(
            OutlinedTextFieldStyle(
                title: "Confirm Password",
                text: confirmPassword ?? "",
                hasError: verification != nil && verification != .valid,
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
            shouldDisplayHint: verification != .valid,
            textContent: confirmPassword,
            backgroundColor: .themeColor(for: .statusFailed),
            hintContent: {
                Group {
                    switch verification {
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
    }
}

private struct PasswordPreview: View {
    @State private var password: String? = nil
    @State private var verification: [PasswordValidator.Verification] = []

    @State private var confirmPassword: String? = nil
    @State private var confirmVerification: PasswordValidator.ConfirmVerification? = nil

    var body: some View {
        VStack {
            PasswordTextField(password: $password, verification: verification)
                .onChange(of: password){
                    verification = PasswordValidator.verify(password)
                    confirmVerification = PasswordValidator.validateMatch(password, confirmPassword)
                }
            ConfirmPasswordTextField(confirmPassword: $confirmPassword, verification: confirmVerification)
                .onChange(of: confirmPassword){
                    confirmVerification = PasswordValidator.validateMatch(password, confirmPassword)
                }
        }
    }
}

#Preview {
    PasswordPreview()
        .environment(\.theme, .default)
}
