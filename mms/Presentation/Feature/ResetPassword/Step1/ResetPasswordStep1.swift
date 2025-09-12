import Combine
import Factory
import Foundation
import shared

@Observable
class ResetPasswordStep1: EventPublisher<ResetPasswordStep1.Event> {
    enum Event {
        case exceedResendLimit(AccountSelection)
        case moveToNextStep(AccountSelection, String)
        case verifyError(AccountSelection)
    }

    static let RetryLimit = 11
    static let RetryCountDownTime = 60.0

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.portalAdapter) private var portalAdapter
    @ObservationIgnored @Injected(\.resetPasswordAdapter) private var resetPasswordAdapter
    @ObservationIgnored @Injected(\.brandConfiguration) private var brandConfiguration

    var locale: SupportLocale {
        brandConfiguration.defaultLocale
    }

    private var cancellables = Set<AnyCancellable>()

    private(set) var isProcessing = false
    private(set) var otpStatus: Portal.OtpStatus = .init(isMailActive: true, isSmsActive: true)
    var accountType: AccountSelection = .mobile

    func initialize() async {
        do {
            otpStatus = try await portalAdapter.getCommonOtpStatus()
            if !otpStatus.isSmsActive, otpStatus.isMailActive { accountType = .email }
        } catch {
            publisher = .error(error)
        }
    }

    private func refreshOtpStatus() {
        asyncScheduler.create { [unowned self] in
            do {
                otpStatus = try await portalAdapter.getCommonOtpStatus()
            } catch {
                publisher = .error(error)
            }
        }
    }

    func requestPasswordReset(_ type: AccountSelection, _ identity: String) {
        isProcessing = true

        asyncScheduler.create { [unowned self] in
            let account = switch type {
            case .mobile:
                Account.Phone(phone: identity, locale: locale)
            case .email:
                Account.Email(email: identity)
            }

            do {
                switch try await resetPasswordAdapter.forgetPassword(account: account) {
                case .success:
                    publisher = .event(.moveToNextStep(type, identity))
                case .overOtpDailyLimit:
                    publisher = .event(.exceedResendLimit(accountType))
                case .otpMaintenance:
                    refreshOtpStatus()
                case .verifyError:
                    publisher = .event(.verifyError(type))
                }
            } catch {
                publisher = .error(error)
            }
            isProcessing = false
        }
    }
}
