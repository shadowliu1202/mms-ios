import Foundation
import shared
import SwiftUI

struct AccountInputFormPage: View {
    init(
        locale: SupportLocale,
        accountType: AccountSelection,
        errorMsg: Binding<LocalizedStringKey?>,
        lockSeconds: Duration,
        submit: @escaping (AccountSelection, String) -> Void
    ) {
        _account = .init(wrappedValue: .init(locale: locale, accountType: accountType))
        self._errorMsg = errorMsg
        self.submit = submit
        self.lockSeconds = lockSeconds
    }

    @StateObject private var account: AccountVerification
    let lockSeconds: Duration
    @Binding var errorMsg: LocalizedStringKey?
    let submit: (AccountSelection, String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                Spacer().frame(height: 12)
                errorMessage(errorMsg)

                switch account.accountType {
                case .mobile:
                    MmsTextField(
                        value: $account.identity ?? account.areaCode,
                        label: "common_mobile",
                        error: account.identityResult
                    )
                    .autocapitalization(.none)
                    .keyboardType(.phonePad)
                case .email:
                    MmsTextField(
                        value: $account.identity ?? "",
                        label: "common_email",
                        error: account.identityResult
                    )
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                }
                Spacer().frame(height: 40)
                submitButton(
                    lockSeconds, !(account.nonPrefixedIdentity != nil && account.identityResult == nil)
                ) {
                    submit(
                        account.accountType,
                        account.nonPrefixedIdentity!
                    )
                }
                Spacer().frame(height: 96)
            }
            .padding(.horizontal, 30)
            .onChange(of: account.identity) { errorMsg = nil }
        }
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

    @ViewBuilder
    private func submitButton(
        _ countDownSecond: Duration, _ disabled: Bool, onPressed: @escaping () -> Void
    ) -> some View {
        Button(
            action: onPressed,
            label: {
                HStack(spacing: 0) {
                    Text("common_get_code")
                    if countDownSecond > .zero {
                        Text("(\(countDownSecond.components.seconds))")
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 48)
            }
        )
        .buttonStyle(.fill)
        .disabled(disabled || countDownSecond > .zero)
    }
}

#Preview {
    AccountInputFormPage(locale: China.shared, accountType: .mobile, errorMsg: .constant(nil), lockSeconds: .zero) { _, _ in
    }
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}

final class AccountVerification: ObservableObject {
    enum VerificationState {
        case empty
        case invalidFormat
        case valid
    }

    init(locale: SupportLocale, accountType: AccountSelection) {
        self.locale = locale
        self.accountType = accountType

        $identity.map { [unowned self] value in
            switch accountType {
            case .mobile:
                isMobileValid(mobile: value)
            case .email:
                isEmailValid(email: value)
            }
        }
        .removeDuplicates()
        .assign(to: &$identityResult)

        $identity.map { [unowned self] value in
            if accountType == .mobile { value?.deletingPrefix(areaCode) } else { value }
        }
        .removeDuplicates()
        .assign(to: &$nonPrefixedIdentity)
    }

    let accountType: AccountSelection
    private let locale: SupportLocale
    lazy var areaCode: String = "+\(Account.Phone.companion.areaCode(locale: locale)) "

    @Published var identity: String? {
        didSet {
            if accountType == .mobile, let identity, !identity.hasPrefix(areaCode) {
                self.identity = areaCode
            }
        }
    }

    @Published private(set) var nonPrefixedIdentity: String? = nil
    @Published private(set) var identityResult: LocalizedStringKey? = nil

    private func isEmailValid(email: String?) -> LocalizedStringKey? {
        guard let email else { return nil }
        return switch email {
        case let email where email.isEmpty:
            "common_field_must_fill"
        case let email where !Account.Email(email: email).isValid():
            "common_error_email_format"
        default:
            nil
        }
    }

    private func isMobileValid(mobile: String?) -> LocalizedStringKey? {
        guard let mobile else { return nil }

        let nonPrefixMobile: String =
            if let spaceIndex = mobile.firstIndex(of: " ") {
                String(mobile[mobile.index(after: spaceIndex)...])
            } else {
                mobile
            }

        return switch nonPrefixMobile {
        case let mobile where mobile.isEmpty:
            "common_field_must_fill"
        case let mobile where Account.Phone.companion.verify(phone: mobile, locale: locale) != .none:
            "common_error_mobile_format"
        default:
            nil
        }
    }
}
