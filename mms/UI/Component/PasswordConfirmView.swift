import Foundation
import SwiftUI

struct PasswordConfirmView: View {
    @State private var isPasswordVisible = false
    @Binding private var password: String
    @Binding private var passwordConfirm: String
    @FocusState private var isFocus: Bool

    private var errorMessage: LocalizedStringKey?

    init(
        password: Binding<String>, passwordConfirm: Binding<String>,
        errorMessage: LocalizedStringKey?
    ) {
        _password = password
        _passwordConfirm = passwordConfirm
        self.errorMessage = errorMessage
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            let showErrorMessage = errorMessage != nil
            VStack(spacing: 0) {
                PasswordField(
                    key: "common_password",
                    isPasswordVisible: $isPasswordVisible,
                    password: $password,
                    visibilityToggle: { isPasswordVisible.toggle() }
                )
                .tag("passwordField")
                .frame(maxHeight: .infinity)

                Separator(color: .textPrimary, lineWidth: 0.5)

                PasswordField(
                    key: "common_password_2",
                    isPasswordVisible: $isPasswordVisible,
                    password: $passwordConfirm,
                    visibilityToggle: nil
                )
                .tag("confirmPasswordField")
                .frame(maxHeight: .infinity)
            }
            .frame(height: 120, alignment: .topLeading)
            .padding(.horizontal, 15)
            .background(isFocus ? .inputFocus : .inputDefault)
            .clipShape(
                .rect(
                    topLeadingRadius: 8,
                    bottomLeadingRadius: showErrorMessage ? 8 : 0,
                    bottomTrailingRadius: showErrorMessage ? 8 : 0,
                    topTrailingRadius: 8
                )
            )
            .focused($isFocus)

            if showErrorMessage, let message = errorMessage {
                Separator(color: .alert, lineWidth: 2)
                Spacer().frame(height: 6)
                Text(message)
                    .font(.system(size: 12))
                    .foregroundStyle(.alert)
            }
        }
    }

    private struct PasswordField: View {
        let key: LocalizedStringKey
        @Binding var isPasswordVisible: Bool
        @Binding var password: String
        @FocusState private var isFocus: Bool
        let visibilityToggle: (() -> Void)?
        var body: some View {
            ZStack(alignment: .topLeading) {
                let shrinkLabel = isFocus || !password.isEmpty
                let textSize: CGFloat = shrinkLabel ? 12 : 14
                let labelOffset: CGFloat = shrinkLabel ? -12 : 0
                let fieldOffset: CGFloat = shrinkLabel ? 10 : 0
                Text(key)
                    .font(.system(size: textSize, weight: .regular))
                    .offset(y: labelOffset)
                    .animation(.spring(duration: 0.2), value: shrinkLabel)
                HStack(spacing: 0) {
                    inputField()
                        .foregroundStyle(.white)
                        .offset(y: fieldOffset)
                        .animation(.spring(duration: 0.2), value: shrinkLabel)
                        .foregroundStyle(.greyScaleWhite)
                        .focused($isFocus)
                        .accentColor(.primaryDefault)
                        .tag("inputField")

                    if let action = visibilityToggle {
                        Image(systemName: isPasswordVisible ? "eye.fill" : "eye.slash.fill")
                            .foregroundStyle(.textPrimary)
                            .onTapGesture { action() }
                    }
                }
            }
        }

        @ViewBuilder
        private func inputField() -> some View {
            if isPasswordVisible {
                TextField(text: $password) {}
            } else {
                SecureField(text: $password, label: {})
            }
        }
    }
}
