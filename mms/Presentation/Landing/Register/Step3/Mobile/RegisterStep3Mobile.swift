import Combine
import Factory
import shared
import SwiftUICore

@Observable
class RegisterStep3Mobile: EventPublisher<RegisterStep3Mobile.Event> {
    enum Event {
        case verified, exceedResendLimit, fatalError, resendSuccess
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.registerAdapter) private var registerAdapter
    @ObservationIgnored @Injected(\.brandConfiguration) private var brandConfiguration

    var locale: SupportLocale {
        brandConfiguration.defaultLocale
    }

    var otpCode: String = "" {
        didSet {
            warningMessage = nil
            isOtpValid = Account.PhoneCompanion().otp(supportLocale: locale).verify(digit: otpCode)
        }
    }

    private(set) var isOtpValid: Bool = false
    private(set) var isProcessing: Bool = false
    private(set) var warningMessage: LocalizedStringKey? = nil

    func verifyOtp(otpCode: String) {
        isProcessing = true

        asyncScheduler.create { [unowned self] in
            do {
                let result = try await registerAdapter.verifyRegistration(otp: otpCode)

                switch result {
                case .success:
                    publisher = .event(.verified)
                case .checkError:
                    warningMessage = "register_step3_incorrect_otp"
                case .retryLimit, .generalError:
                    publisher = .event(.fatalError)
                }
            } catch {
                publisher = .error(error)
            }
            isProcessing = false
        }
    }

    func resendOtp() {
        asyncScheduler.create { [unowned self] in
            do {
                let result = try await registerAdapter.resendRegisterOtp()
                switch result {
                case .success:
                    publisher = .event(.resendSuccess)
                case .otpDailyLimit:
                    publisher = .event(.exceedResendLimit)
                case .otpRetryLimit, .generalError:
                    publisher = .event(.fatalError)
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
