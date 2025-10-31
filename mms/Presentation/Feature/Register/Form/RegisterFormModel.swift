import Factory
import Foundation
import shared

@Observable
class RegisterFormModel: EventPublisher<RegisterFormModel.Event> {
    enum Event {
        case proceedOtpVerification, accountHasBeenCreated, underMaintenance, overDailyLimit, frequentRequest
    }

    enum NameVerification {
        case empty, formatError, valid
    }

    enum PasswordVerification {
        case empty, formatError, valid
    }

    enum PasswordConfirmVerification {
        case empty, notEqual, valid
    }

    enum MobileVerification {
        case empty, formatError, valid
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.registerAdapter) private var registerAdapter
    @ObservationIgnored @Injected(\.brandConfiguration) private var brandConfiguration

    private(set) var otpStatus: OtpStatus? = nil
    
    func initalize() {
        otpStatus = .init(isSmsActive: true, isMailActive: true) //TODO: Fetch Api
    }
    
    var firstName: String?
    var firstNameVerification: NameVerification? {
        guard let firstName else { return nil }
        if firstName.isEmpty { return .empty }

        if RealName.companion.validator().validate(name: firstName) != RealNamePatternVerifyStatus.Pass() {
            return .formatError
        }

        return .valid
    }

    var lastName: String?
    var lastNameVerification: NameVerification? {
        guard let lastName else { return nil }
        if lastName.isEmpty { return .empty }

        if RealName.companion.validator().validate(name: lastName) != RealNamePatternVerifyStatus.Pass() {
            return .formatError
        }

        return .valid
    }

    var password: String?
    var passwordVerification: PasswordVerification? {
        guard let password else { return nil }
        if password.isEmpty { return .empty }

        if !UserPassword.companion.verify(password: password) {
            return .formatError
        }

        return .valid
    }

    var confirmPassword: String?

    var confirmPasswordVerification: PasswordConfirmVerification? {
        guard let confirmPassword else { return nil }
        if confirmPassword != password { return .notEqual }
        return .valid
    }

    var mobilePrefix: String {
        "+\(MobileNumberFormatCompanion().create(locale: brandConfiguration.defaultLocale).areaCode())"
    }

    var mobile: String?
    var mobileVerification: MobileVerification? {
        guard let mobile else { return nil }
        if mobile.isEmpty { return .empty }

        if Account.PhoneCompanion().verify(phone: mobile, locale: brandConfiguration.defaultLocale) != .none {
            return .formatError
        }

        return .valid
    }

    var isFieldsValid: Bool {
        guard let firstNameVerification,
              let lastNameVerification,
              let passwordVerification,
              let confirmPasswordVerification,
              let mobileVerification
        else {
            return false
        }

        return firstNameVerification == .valid &&
            lastNameVerification == .valid &&
            passwordVerification == .valid &&
            confirmPasswordVerification == .valid &&
            mobileVerification == .valid
    }

    func submit(firstName: String, lastName: String, password: String, mobile: String) {
        asyncScheduler.create { [unowned self] in
            do {
                let status = try await registerAdapter.register(
                    account: .init(
                        username: .init(firstName: firstName, lastName: lastName),
                        type: .Phone(phone: mobile, locale: brandConfiguration.defaultLocale)
                    ),
                    password: .init(value: password)
                )

                switch status {
                case .success:
                    publisher = .event(.proceedOtpVerification)

                case .playerAlreadyExist:
                    publisher = .event(.accountHasBeenCreated)

                case .otpUnderMaintenance:
                    publisher = .event(.underMaintenance)

                case .overOtpDailyLimit:
                    publisher = .event(.overDailyLimit)

                case .playerRegisterBlock:
                    publisher = .event(.frequentRequest)
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
