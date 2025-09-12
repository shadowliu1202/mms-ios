import Combine
import Factory
import Foundation
import shared
import SwiftUI

@Observable
class RegisterStep3Email: EventPublisher<RegisterStep3Email.Event> {
    private static let AutoVerifyInterval: TimeInterval = 5
    enum Event {
        case verified(SupportLocale),
             invalid,
             resendSuccess,
             exceedLimit
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.registerAdapter) private var registerAdapter
    @ObservationIgnored @Injected(\.uiConfiguration) private var uiConfiguration

    var isAutoVerifyShown: Bool {
        uiConfiguration.showRegisterAutoVerifyToggle
    }

    var isAutoVerify: Bool = true

    func initialize(identity: String, password: String) async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(5))

            guard isAutoVerify else { continue }

            let event = try? await verifyAndLogin(identity, password)
            if let event, case .verified = event {
                publisher = .event(event)
            }
        }
    }

    func manualVerify(_ identity: String, _ password: String) {
        asyncScheduler.create { [unowned self] in
            do {
                publisher = try await .event(verifyAndLogin(identity, password))
            } catch {
                publisher = .error(error)
            }
        }
    }

    private func verifyAndLogin(_ identity: String, _ password: String) async throws -> Event {
        do {
            try await registerAdapter.verifyRegistration(accountIdentify: identity, accountPassword: password)
            return .verified(SupportLocaleCompanion().default())
        } catch _ as AccountNotVerifiedException {
            return .invalid
        } catch {
            throw error
        }
    }

    func resend() {
        asyncScheduler.create { [unowned self] in
            do {
                switch try await registerAdapter.resendRegisterOtp() {
                case .success:
                    publisher = .event(.resendSuccess)
                case .otpDailyLimit, .otpRetryLimit, .generalError:
                    publisher = .event(.exceedLimit)
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
