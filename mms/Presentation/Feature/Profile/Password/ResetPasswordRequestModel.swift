import Foundation
import shared
import SwiftUI
import Factory

@Observable
class ResetPasswordRequestModel: EventPublisher<ResetPasswordRequestModel.Event> {
    enum Event {
        case underMaintenance, emailSendLimitExceeded, mobileSendLimitExceeded, success(AccountType)
    }
    
    @ObservationIgnored @Injected(\.resetPasswordAdapter) private var resetPasswordAdapter
    
    func request(_ accountType: AccountType) {
        Task {
            do {
                try await resetPasswordAdapter.resetPassword(accountType: accountType)
                publisher = .event(.success(accountType))
            } catch let nsError as NSError {
                switch nsError.kotlinException {
                case let exception as OtpRequestException:
                    switch onEnum(of: exception) {
                    case .serviceUnavailableException:
                        publisher = .event(.underMaintenance)
                    case .exceedLimitException:
                        publisher = .event(accountType == .mobile ? .mobileSendLimitExceeded : .emailSendLimitExceeded)
                    }
                default:
                    publisher = .error(nsError)
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
