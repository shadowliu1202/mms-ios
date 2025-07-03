import Combine
import Factory
import Foundation
import shared

class OtpLoginObject: ComposeObservableObject<OtpLoginObject.Event> {
    enum Event {
        case exceedResendLimit(AccountSelection)
        case moveToNextStep(AccountSelection, String)
    }

    struct State {
        var locale: SupportLocale = Vietnam.shared
        var isProcessing = false
        private(set) var mobileErrorMessageKey: String? = nil
        private(set) var emailErrorMessageKey: String? = nil

        mutating func setErrorMessage(_ type: AccountSelection, _ message: String?) {
            switch type {
            case .mobile:
                mobileErrorMessageKey = message
            case .email:
                emailErrorMessageKey = message
            }
        }
    }

    @ObservationIgnored @Injected(\.loginAdapter) private var loginAdapter
    @ObservationIgnored @Injected(\.brandConfiguration) private var brandConfiguration

    @Published private(set) var state: State = .init()
    @Published var accountType: AccountSelection = .mobile
    @Published private(set) var otpStatus: OtpStatus = .init(isSmsActive: true, isMailActive: true)

    override init() {
        super.init()
        state = State(locale: brandConfiguration.defaultLocale)
        Task { @MainActor [unowned self] in
            let status = try await loginAdapter.getOtpStatus()
            if !status.isSmsActive, status.isMailActive {
                accountType = .email
            }
        }
    }

    func clearErrorMessage(_ accountType: AccountSelection) {
        state.setErrorMessage(accountType, nil)
    }

    func refreshOtpStatus() {
        Task { @MainActor [unowned self] in
            do {
                otpStatus = try await loginAdapter.getOtpStatus()
            } catch {
                publisher = .error(error)
            }
        }
    }

    func requestOTP(_ type: AccountSelection, _ identity: String) {
        Task { @MainActor [unowned self] in
            do {
                state.isProcessing = true
                let account: Account = switch type {
                case .mobile:
                    .Phone(phone: identity, locale: brandConfiguration.defaultLocale)
                case .email:
                    .Email(email: identity)
                }
                let result = try await loginAdapter.requestOtpLogin(account: account)
                switch result {
                case .success:
                    publisher = .event(.moveToNextStep(type, identity))
                case .underMaintenance:
                    refreshOtpStatus()
                case .overLimit:
                    publisher = .event(.exceedResendLimit(accountType))
                case .playerNotAvailable:
                    clearErrorMessage(accountType)
                case .playerSuspended:
                    state.setErrorMessage(accountType, "common_kick_out_suspend")
                }
            } catch {
                state.isProcessing = false
                state.setErrorMessage(accountType, "common_error_message")
            }
        }
    }
}
