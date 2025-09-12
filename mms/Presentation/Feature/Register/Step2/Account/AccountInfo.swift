import Combine
import Foundation
import shared
import SwiftUICore

extension RegisterStep2 {
    @Observable
    class AccountInfo {
        init(locale: SupportLocale, accountType: AccountSelection) {
            self.locale = locale
            self.accountType = accountType
        }

        let accountType: AccountSelection
        private let locale: SupportLocale

        var areaCode: String {
            "+" + Account.PhoneCompanion().areaCode(locale: locale) + " "
        }

        var identity: String? {
            didSet {
                if accountType == .mobile, identity != nil, !identity!.hasPrefix(areaCode) { identity = areaCode }
            }
        }

        var nonPrefixedIdentity: String? {
            if accountType == .mobile { identity?.deletingPrefix(areaCode) } else { identity }
        }

        var identityResult: LocalizedStringKey? {
            switch accountType {
            case .mobile:
                isMobileValid(mobile: identity)
            case .email:
                isEmailValid(email: identity)
            }
        }

        var name: String? {
            didSet {
                nameResult = verifyName(by: name)
            }
        }

        private(set) var nameResult: LocalizedStringKey?

        var password: String?
        var passwordConfirm: String?
        var passwordResult: LocalizedStringKey? {
            verifyPasswords(by: password, matches: passwordConfirm)
        }

        private var identityValid: Bool {
            identity != nil && identityResult == nil
        }

        private var nameValid: Bool {
            name != nil && nameResult == nil
        }

        private var passwordValid: Bool {
            password != nil && passwordConfirm != nil && passwordResult == nil
        }

        var isSubmitValid: Bool {
            identityValid && nameValid && passwordValid
        }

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
