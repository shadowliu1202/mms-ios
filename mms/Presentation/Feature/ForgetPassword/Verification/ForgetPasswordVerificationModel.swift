import Factory
import Foundation

@Observable
class ForgetPasswordVerificationModel: EventPublisher<ForgetPasswordVerificationModel.Event> {
    enum Event {
        case resent, incorrect, verified, failed
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.resetPasswordAdapter) private var resetPasswordAdapter

    func resendOtp() {
        asyncScheduler.create { [unowned self] in
            do {
                switch try await resetPasswordAdapter.resendOtp() {
                case .success:
                    publisher = .event(.resent)
                case .overOtpDailyLimit:
                    publisher = .event(.failed)
                case .generalError:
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
                switch  try await resetPasswordAdapter.verifyResetOtp(otp: otp){
                case .success:
                    publisher = .event(.verified)
                case .generalError:
                    publisher = .event(.failed)
                case .otpCheckError:
                    publisher = .event(.incorrect)
                }
            }  catch {
                publisher = .error(error)
            }
        }
    }
}
