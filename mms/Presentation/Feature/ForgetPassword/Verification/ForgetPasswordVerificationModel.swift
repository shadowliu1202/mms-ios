import Factory
import Foundation
import shared

@Observable
class ForgetPasswordVerificationModel: EventPublisher<ForgetPasswordVerificationModel.Event> {
    enum Event {
        case resent,
             resendLimitExceeded,
             emailDailyResendLimitExceeded,
             mobileDailyResendLimitExceeded,
             underMaintenance,
             verified,
             incorrect,
             failed
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.forgetPasswordAdapter) private var forgetPasswordAdapter

    private let identity: String

    init(identity: String) {
        self.identity = identity
    }
    
    func resendOtp() {
        asyncScheduler.create { [unowned self] in
            do {
                try await forgetPasswordAdapter.resendOtp()

                publisher = .event(.resent)
            } catch let nsError as NSError {
                switch nsError.kotlinException {
                case let exception as OtpResendException:
                    switch onEnum(of: exception) {
                    case .coolingDownException:
                        break
                    case .exceedSendLimitException:
                        publisher = .event(.resendLimitExceeded)
                    case .exceedDailyLimitException:
                        publisher = .event(identity
                            .allSatisfy(\.isNumber) ? .mobileDailyResendLimitExceeded : .emailDailyResendLimitExceeded)
                    case .serviceUnavailableException:
                        publisher = .event(.underMaintenance)
                    }
                case _ as FlowException:
                    publisher = .event(.failed)
                default:
                    publisher = .error(nsError)
                }
            } catch {
                publisher = .error(error)
            }
        }
    }

    func verifyOtp(_ otp: String) {
        asyncScheduler.create { [unowned self] in
            do {
                try await forgetPasswordAdapter.verifyResetOtp(otp: otp)

                publisher = .event(.verified)
            } catch let nsError as NSError {
                switch nsError.kotlinException {
                case let exception as OtpVerifyException:
                    switch onEnum(of: exception) {
                    case .invalidCodeException:
                        publisher = .event(.incorrect)
                    }

                case _ as FlowException:
                    publisher = .event(.failed)

                default:
                    publisher = .error(nsError)
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
