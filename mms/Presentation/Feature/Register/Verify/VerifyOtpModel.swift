import Factory
import Foundation

@Observable
class VerifyOtpModel: EventPublisher<VerifyOtpModel.Event> {
    enum Event {
        case resent, verified, failed
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.registerAdapter) private var registerAdapter

    var otp: String?
    var otpVerification: Bool {
        otp?.count == 6 && otp?.allSatisfy(\.isNumber) == true
    }

    var showIncorrectOtpHint: Bool = false
    private(set) var nextOtpAvailableTime: Date = .init().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)

    func resendOtp() {
        asyncScheduler.create { [unowned self] in
            do {
                switch try await registerAdapter.resendRegisterOtp() {
                case .success:
                    nextOtpAvailableTime = .init().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)
                    publisher = .event(.resent)
                case .otpDailyLimit,
                     .otpRetryLimit,
                     .coolDownNotMeet,
                     .generalError:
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
                switch try await registerAdapter.verifyRegistration(otp: otp) {
                case .success:
                    publisher = .event(.verified)
                case .checkError:
                    showIncorrectOtpHint = true
                case .retryLimit, .generalError:
                    publisher = .event(.failed)
                }
            } catch {
                publisher = .event(.failed)
            }
        }
    }
}
