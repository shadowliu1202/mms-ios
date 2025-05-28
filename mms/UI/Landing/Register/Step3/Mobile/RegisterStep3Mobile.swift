import Combine
import Factory
import shared
import SwiftUICore

class RegisterStep3Mobile: ComposeObservableObject<RegisterStep3Mobile.Event> {
    enum Event {
        case verified, exceedResendLimit, fatalError, resendSuccess
    }

    @Injected(\.asyncScheduler) private var asyncScheduler
    @Injected(\.registerAdapter) private var registerAdapter
    @Injected(\.brandConfiguration) private var brandConfiguration

    lazy var locale: SupportLocale = brandConfiguration.defaultLocale

    @Published var otpCode: String = ""
    @Published private(set) var isOtpValid: Bool = false
    @Published private(set) var isProcessing: Bool = false
    @Published private(set) var warningMessage: LocalizedStringKey? = nil

    override init() {
        super.init()
        $otpCode
            .handleEvents(receiveOutput: { [unowned self] _ in warningMessage = nil })
            .map { [unowned self] value in
                Account.PhoneCompanion().otp(supportLocale: locale).verify(digit: value)
            }
            .assign(to: &$isOtpValid)
    }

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
