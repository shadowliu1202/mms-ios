import Foundation
import shared
import SwiftUI

extension RegisterStep2View {
    struct AccountInfoView: View {
        init(
            locale: SupportLocale,
            accountType: AccountSelection,
            warningMessage: Binding<RegisterStep2.Warning?>,
            submit: @escaping (AccountSelection, String, String, String) -> Void
        ) {
            _account = .init(wrappedValue: .init(locale: locale, accountType: accountType))
            _warningMessage = warningMessage
            self.submit = submit
        }

        @State private var account: RegisterStep2.AccountInfo
        @Binding var warningMessage: RegisterStep2.Warning?

        let submit: (AccountSelection, String, String, String) -> Void

        var body: some View {
            ScrollView {
                VStack(alignment: .leading) {
                    Spacer().fixed(20)
                    switch account.accountType {
                    case .mobile:
                        errorMessage(warningMessage?.toMobileKey())
                    case .email:
                        errorMessage(warningMessage?.toEmailKey())
                    }

                    switch account.accountType {
                    case .mobile:
                        MmsTextField(
                            value: $account.identity ?? account.areaCode,
                            label: "common_mobile",
                            error: account.identityResult
                        )
                        .keyboardType(.phonePad)
                    case .email:
                        MmsTextField(
                            value: $account.identity ?? "",
                            label: "common_email",
                            error: account.identityResult
                        )
                        .keyboardType(.emailAddress)
                    }
                    Spacer().frame(height: 12)
                    MmsTextField(
                        value: $account.name ?? "",
                        label: "common_realname",
                        error: account.nameResult
                    )
                    .keyboardType(.default)
                    Spacer().frame(height: 12)
                    ConfirmPasswordField(
                        password: $account.password ?? "",
                        confirmPassword: $account.passwordConfirm ?? "",
                        hintState: account.passwordResult == nil ? .general : .error(account.passwordResult ?? "")
                    )
                    Spacer().frame(height: 12)
                    Text("common_password_tips_1")
                        .font(.system(size: 14, weight: .medium))
                    Spacer().frame(height: 40)
                    Button {
                        submit(
                            account.accountType,
                            account.nonPrefixedIdentity!,
                            account.name!,
                            account.password!
                        )
                    } label: {
                        Text("common_next")
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                    }
                    .buttonStyle(.fill)
                    .disabled(!account.isSubmitValid)
                    Spacer().frame(height: 96)
                }
                .padding(.horizontal, 30)
            }
            .onChange(of: account.identity) { warningMessage = nil }
            .onChange(of: account.name) { warningMessage = nil }
            .onChange(of: account.password) { warningMessage = nil }
            .onChange(of: account.passwordConfirm) { warningMessage = nil }
        }

        @ViewBuilder
        private func errorMessage(_ key: LocalizedStringKey?) -> some View {
            if let key {
                Group {
                    Text(key)
                    Spacer().frame(height: 12)
                }
            }
        }
    }
}

private extension RegisterStep2.Warning {
    func toMobileKey() -> LocalizedStringKey {
        switch self {
        case .overLimit:
            "common_sms_otp_exeed_send_limit"
        case .accountExist:
            "common_error_phone_verify"
        }
    }

    func toEmailKey() -> LocalizedStringKey {
        switch self {
        case .overLimit:
            "common_email_otp_exeed_send_limit"
        case .accountExist:
            "common_error_email_verify"
        }
    }
}
