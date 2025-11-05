import Factory
import Foundation
import shared

@Observable
class VerifyOtpModel: EventPublisher<VerifyOtpModel.Event> {
    enum Event {
        case resent,
             resendLimitExceeded,
             dailyResendLimitExceeded,
             underMaintenance,
             verified,
             incorrect,
             failed
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.registerAdapter) private var registerAdapter

    var otp: String?
    var otpVerification: Bool {
        otp?.count == 6 && otp?.allSatisfy(\.isNumber) == true
    }

    func resendOtp() {
        asyncScheduler.create { [unowned self] in
            do {
                try await registerAdapter.resendRegisterOtp()

                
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
                        publisher = .event(.dailyResendLimitExceeded)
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
                try await registerAdapter.verifyRegistration(otp: otp)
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
