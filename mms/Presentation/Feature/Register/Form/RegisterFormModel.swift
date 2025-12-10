import Factory
import Foundation
import shared

@Observable
class RegisterFormModel: EventPublisher<RegisterFormModel.Event> {
    enum Event {
        case proceedOtpVerification(mobile: String), accountHasBeenCreated, underMaintenance, overDailyLimit, frequentRequest
    }

    enum MobileVerification {
        case empty, formatError, valid
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.registerAdapter) private var registerAdapter
    @ObservationIgnored @Injected(\.brandConfiguration) private var brandConfiguration

    private(set) var otpStatus: OtpStatus? = nil

    func initialize() {
        otpStatus = .init(isSmsActive: true, isMailActive: true) // TODO: Fetch Api
    }

    var mobilePrefix: String {
        "+\(MobileNumberFormatCompanion().create(locale: brandConfiguration.defaultLocale).areaCode())"
    }

    func submit(firstName: String, lastName: String, password: String, birthday: Date, mobile: String) {
        asyncScheduler.create { [unowned self] in
            do {
                
                try await registerAdapter.register(
                    account: .init(
                        username: .init(firstName: firstName, lastName: lastName),
                        birthday: birthday.toInstant(),
                        type: .Phone(phone: mobile, locale: brandConfiguration.defaultLocale)
                    ),
                    password: .init(value: password)
                )

                publisher = .event(.proceedOtpVerification(mobile: mobile))
            } catch let nsError as NSError {
                switch nsError.kotlinException {
                case let exception as RegistrationException:
                    switch onEnum(of: exception) {
                    case .duplicatedAccountException:
                        publisher = .event(.accountHasBeenCreated)
                    case .temporaryForbiddenException:
                        publisher = .event(.frequentRequest)
                    case .unsupportedAccountTypeException:
                        break
                    }
                case let exception as OtpRequestException:
                    switch onEnum(of: exception) {
                    case .serviceUnavailableException:
                        publisher = .event(.underMaintenance)
                    case .exceedLimitException:
                        publisher = .event(.overDailyLimit)
                    }
                default:
                    publisher = .error(nsError)
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
