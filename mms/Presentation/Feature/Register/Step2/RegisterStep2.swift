import Combine
import Factory
import Foundation
import shared
import SwiftUI

@Observable
class RegisterStep2: EventPublisher<RegisterStep2.Event> {
    enum Warning {
        case overLimit, accountExist
    }

    enum Event {
        case blocked,
             proceedRegistration(AccountSelection, identity: String, password: String),
             notifyErrorMessage(AccountSelection, RegisterStep2.Warning)
    }

    @Injected(\.asyncScheduler) @ObservationIgnored private var asyncScheduler
    @Injected(\.registerAdapter) @ObservationIgnored private var registerAdapter
    @Injected(\.portalAdapter) @ObservationIgnored private var portalAdapter
    @Injected(\.brandConfiguration) @ObservationIgnored private var brandConfiguration

    @ObservationIgnored lazy var locale: SupportLocale = brandConfiguration.defaultLocale

    var accountType: AccountSelection = .mobile
    private(set) var isProcessing: Bool = false
    private(set) var otpStatus: Portal.OtpStatus = .init(isMailActive: true, isSmsActive: true)

    func initialize() async {
        do {
            otpStatus = try await portalAdapter.getCommonOtpStatus()
            if !otpStatus.isSmsActive && otpStatus.isMailActive { accountType = .email }
        } catch {
            publisher = .error(error)
        }
    }

    func requestRegister(_ accountType: AccountSelection, _ identity: String, _ withdrawalName: String, _ password: String) {
        isProcessing = true
        asyncScheduler.create { [unowned self] in
            do {
                let account = switch accountType {
                case .mobile:
                    Account.Phone(phone: identity, locale: locale)
                case .email:
                    Account.Email(email: identity)
                }
                let requestRegisterStatus = try await registerAdapter.register(
                    account: UserAccount(username: RealName(value: withdrawalName, locale: locale), type: account),
                    password: UserPassword(value: password),
                    locale: locale
                )
                switch requestRegisterStatus {
                case .success:
                    publisher = .event(.proceedRegistration(accountType, identity: identity, password: password))
                case .otpUnderMaintenance:
                    refreshOtpStatus()
                case .overOtpDailyLimit:
                    publisher = .event(.notifyErrorMessage(accountType, .overLimit))
                case .playerAlreadyExist:
                    publisher = .event(.notifyErrorMessage(accountType, .accountExist))
                case .playerRegisterBlock:
                    publisher = .event(.blocked)
                }
            } catch {
                publisher = .error(error)
            }
            isProcessing = false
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
}
