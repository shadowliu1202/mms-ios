import Combine
import Factory
import Foundation
import shared

class OtpVerification: ComposeObservableObject<OtpVerification.Event> {
    enum Event {
        case verified, exceedResendLimit, fatalError, resendSuccess, otpCheckError
    }

    @Injected(\.asyncScheduler) private var asyncScheduler
    @Injected(\.resetPasswordAdapter) private var resetPasswordAdapter
    @Injected(\.brandConfiguration) private var brandConfiguration

    lazy var locale: SupportLocale = brandConfiguration.defaultLocale
    private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    @Published private var nextAvailableSendTime: Date =
        .init().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)
    {
        didSet {
            resendDuration = calculateDuration(until: nextAvailableSendTime)
        }
    }

    @Published private(set) var isProcessing: Bool = false
    @Published var otpCode: String = "" {
        didSet {
            isOtpValid = Account.PhoneCompanion().otp(supportLocale: locale).verify(digit: otpCode)
        }
    }

    @Published var resendDuration: Duration =
        .seconds(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)
    @Published var isOtpValid: Bool = false

    override init() {
        super.init()
        timer.map { [unowned self] _ in calculateDuration(until: nextAvailableSendTime) }
            .assign(to: &$resendDuration)
    }

    func verifyResetOtp(otpCode: String) {
        isProcessing = true
        asyncScheduler.create { [unowned self] in
            do {
                switch try await resetPasswordAdapter.verifyResetOtp(otp: otpCode) {
                case .success:
                    publisher = .event(.verified)
                case .generalError:
                    publisher = .event(.fatalError)
                case .otpCheckError:
                    publisher = .event(.otpCheckError)
                }
            } catch {
                publisher = .error(error)
            }
            isProcessing = false
        }
    }

    func resendOtp() {
        isProcessing = true
        asyncScheduler.create { [unowned self] in
            do {
                switch try await resetPasswordAdapter.resendOtp() {
                case .success:
                    nextAvailableSendTime = .init().addingTimeInterval(
                        BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS
                    )
                    publisher = .event(.resendSuccess)
                case .overOtpDailyLimit:
                    publisher = .event(.exceedResendLimit)
                case .generalError:
                    publisher = .event(.fatalError)
                }
            } catch {
                publisher = .error(error)
            }
            isProcessing = false
        }
    }

    private func calculateDuration(until date: Date) -> Duration {
        let seconds = Date().distance(to: date)
        return if seconds > 0 { .seconds(seconds) } else { .zero }
    }
}
