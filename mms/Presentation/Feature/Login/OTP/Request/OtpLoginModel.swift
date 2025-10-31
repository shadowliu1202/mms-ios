import Factory
import Foundation
import shared

@Observable
class OtpLoginModel: EventPublisher<OtpLoginModel.Event> {
    enum Event {
        case underMaintenance, reachedSendLimit, success(identity: String)
    }

    @ObservationIgnored @Injected(\.brandConfiguration) private var brandConfiguration
    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.loginAdapter) private var loginAdapter

    func requestOtp(identity: String) {
        asyncScheduler.create { [unowned self] in
            do {
                let result = try await loginAdapter.requestOtp(
                    account: identity.allSatisfy(\.isNumber) ?
                        Account.Phone(phone: identity, locale: brandConfiguration.defaultLocale) : Account.Email(email: identity)
                )
                
                switch result {
                case .success:
                    publisher = .event(.success(identity: identity))
                case .underMaintenance:
                    publisher = .event(.underMaintenance)
                case .overLimit:
                    publisher = .event(.reachedSendLimit)
                case .playerNotAvailable, .playerSuspended:
                    break //TODO remove: 不應發生
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
