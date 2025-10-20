import Combine
import Factory
import shared
import SwiftUI

@Observable
class OtpLoginStep2: EventPublisher<OtpLoginStep2.Event> {
    enum Event {
        case verified(SupportLocale, LoginDto.DefaultProductType?), exceedResendLimit(AccountSelection), fatalError, resendSuccess
    }

    struct State {
        var verifyError: String? = nil
        var isProcessing: Bool = false
    }

    @ObservationIgnored @Injected(\.contextConfiguration) private var contextConfiguration
    @ObservationIgnored @Injected(\.loginAdapter) private var loginAdapter
    var state: State = .init()
    var accountType: AccountSelection = .mobile

    func clearError() {
        state.verifyError = nil
    }

    func isOtpValid(otp: String) -> Bool {
        return otp.count { $0.isWholeNumber } == validOtpLength(account: accountType)
    }

    func validOtpLength(account: AccountSelection) -> Int {
        return 0
//        return switch account {
//        case .mobile:
//            Int(Account.PhoneCompanion.shared.otp(supportLocale: contextConfiguration.userLocale).validLength())
//        case .email:
//            Int(Account.EmailCompanion.shared.otp(supportLocale: contextConfiguration.userLocale).validLength())
//        }
    }

    func verifyOtpLogin(otpCode: String) {
        Task { @MainActor in
            state.isProcessing = true
            do {
                let player = try await loginAdapter.otpLogin(otp: otpCode)
                publisher = .event(.verified(player.playerLocale, player.defaultProductType))
            } catch let error as WrongOtpException {
                if error.overLimit {
                    publisher = .event(.fatalError)
                } else {
                    state.verifyError = "common_otp_content_error"
                }
            } catch {
                print("Test verifyOtpLogin error: \(error)")
                publisher = .error(error)
            }
            state.isProcessing = false
        }
    }

    func resendOtp() {
        Task { @MainActor in
            do {
                let result = try await loginAdapter.resendOtp()
                switch result {
                case .success:
                    publisher = .event(.resendSuccess)
                case .underMaintenance:
                    publisher = .event(.fatalError)
                case .overLimit:
                    publisher = .event(.exceedResendLimit(accountType))
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
