import Combine
import Foundation
import shared
import SwiftUICore

extension RegisterStep2 {
    class AccountInfo: ObservableObject {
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

            $name.map { [unowned self] value in verifyName(by: value) }
                .removeDuplicates()
                .assign(to: &$nameResult)

            $password.combineLatest($passwordConfirm).map { [unowned self] password, confirmPassword in
                verifyPasswords(by: password, matches: confirmPassword)
            }
            .removeDuplicates()
            .assign(to: &$passwordResult)

            let identityValid = $identity.combineLatest($identityResult).map { $0 != nil && $1 == nil }
            let nameValid = $name.combineLatest($nameResult).map { $0 != nil && $1 == nil }
            let passwordValid = $password.combineLatest($passwordConfirm, $passwordResult).map { $0 != nil && $1 != nil && $2 == nil }

            Publishers.CombineLatest3(identityValid, nameValid, passwordValid)
                .map { $0 && $1 && $2 }
                .removeDuplicates()
                .assign(to: &$isSubmitValid)
        }

        let accountType: AccountSelection
        private let locale: SupportLocale

        lazy var areaCode: String = "+" + Account.PhoneCompanion().areaCode(locale: locale) + " "

        @Published var identity: String? = nil {
            didSet {
                if accountType == .mobile,
                   identity != nil,
                   !identity!.hasPrefix(areaCode)
                { identity = areaCode }
            }
        }

        @Published private(set) var nonPrefixedIdentity: String? = nil
        @Published private(set) var identityResult: LocalizedStringKey? = nil

        @Published var name: String? = nil
        @Published private(set) var nameResult: LocalizedStringKey? = nil

        @Published var password: String? = nil
        @Published var passwordConfirm: String? = nil
        @Published private(set) var passwordResult: LocalizedStringKey? = nil

        @Published private(set) var isSubmitValid: Bool = false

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

            let nonPrefixMobile: String = if let spaceIndex = mobile.firstIndex(of: " ") {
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

        private func verifyName(by value: String?) -> LocalizedStringKey? {
            guard let value else { return nil }
            return switch onEnum(of: RealName.companion.validator(locale: locale).validate(name: value)) {
            case .conjunctiveBlank:
                "register_name_format_error_conjunctive_blank"
            case .emptyAccountName:
                "common_field_must_fill"
            case let .exceededLength(length):
                "register_name_format_error_length_limitation \(length)"
            case .forbiddenLanguage:
                "register_name_format_error_only_vn_eng"
            case .forbiddenNumberOrSymbol:
                "register_name_format_error_no_number_symbol"
            case .headOrTailBlank:
                "register_name_format_error_blank_before_and_after"
            case .invalidNameFormat:
                "register_step2_name_format_error"
            case .none:
                nil
            }
        }

        private func verifyPasswords(by _: String?, matches _: String?) -> LocalizedStringKey? {
            if password == nil && passwordConfirm == nil { return nil }

            return if password == nil || password!.isEmpty {
                "common_field_must_fill"
            } else if !UserPassword.companion.verify(password: password!) {
                "common_field_format_incorrect"
            } else if password != passwordConfirm {
                "register_step2_password_not_match"
            } else {
                nil
            }
        }
    }
}

private extension String {
    func deletingPrefix(_ prefix: String) -> String {
        guard hasPrefix(prefix) else { return self }
        return String(dropFirst(prefix.count))
    }
}
