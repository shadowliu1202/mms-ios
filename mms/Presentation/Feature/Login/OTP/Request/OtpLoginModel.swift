import Factory
import Foundation
import shared

@Observable
class OtpLoginModel: EventPublisher<OtpLoginModel.Event> {
    enum Event {
        case underMaintenance, emailSendLimitExceeded, mobileSendLimitExceeded, success(identity: String)
    }

    @ObservationIgnored @Injected(\.brandConfiguration) private var brandConfiguration
    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.loginAdapter) private var loginAdapter

    func requestOtp(identity: String) {
        asyncScheduler.create { [unowned self] in
            let account = identity.allSatisfy(\.isNumber) ?
                Account.Phone(phone: identity, locale: brandConfiguration.defaultLocale) : Account.Email(email: identity)
            do {
                try await loginAdapter.requestOtp(account: account)

                publisher = .event(.success(identity: identity))
            } catch let nsError as NSError {
                switch nsError.kotlinException {
                case let exception as OtpRequestException:
                    switch onEnum(of: exception) {
                    case .serviceUnavailableException:
                        publisher = .event(.underMaintenance)
                    case .exceedLimitException:
                        publisher = .event(account is Account.Phone ? .mobileSendLimitExceeded : .emailSendLimitExceeded)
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
