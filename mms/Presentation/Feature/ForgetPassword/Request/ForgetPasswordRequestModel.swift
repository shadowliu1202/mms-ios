import Factory
import Foundation
import shared

@Observable
class ForgetPasswordRequestModel: EventPublisher<ForgetPasswordRequestModel.Event> {
    enum Event {
        case underMaintenance, emailSendLimitExceeded, mobileSendLimitExceeded, success(identity: String)
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.forgetPasswordAdapter) private var resetPasswordAdapter

    func requestOtp(identity: String) {
        asyncScheduler.create { [unowned self] in
            do {
                try await resetPasswordAdapter.forgetPassword(account: identity)

                publisher = .event(.success(identity: identity))
            } catch let nsError as NSError {
                switch nsError.kotlinException {
                case let exception as OtpRequestException:
                    switch onEnum(of: exception) {
                    case .serviceUnavailableException:
                        publisher = .event(.underMaintenance)
                    case .exceedLimitException:
                        publisher = .event(identity.allSatisfy(\.isNumber) ? .mobileSendLimitExceeded : .emailSendLimitExceeded)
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
