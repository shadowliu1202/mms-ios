import Factory
import Foundation
import shared

@Observable
class OtpLoginVerificationModel: EventPublisher<OtpLoginVerificationModel.Event> {
    enum Event {
        case resent, incorrect, verified, failed
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.loginAdapter) private var loginAdapter

    func resendOtp() {
        asyncScheduler.create { [unowned self] in
            do {
                switch try await loginAdapter.resendOtp() {
                case .success:
                    publisher = .event(.resent)
                case .underMaintenance:
                    publisher = .event(.failed)
                case .overLimit:
                    publisher = .event(.failed)
                }
            } catch {
                publisher = .event(.failed)
            }
        }
    }

    func verifyOtp(_ otp: String) {
        asyncScheduler.create { [unowned self] in
            do {
                try await loginAdapter.login(otp: otp)

                publisher = .event(.verified)
            } catch let nsError as NSError {
                switch nsError.kotlinException {
                case let exception as WrongOtpException:
                    publisher = .event(exception.overLimit ? .incorrect : .failed)
                default:
                    publisher = .error(nsError)
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
