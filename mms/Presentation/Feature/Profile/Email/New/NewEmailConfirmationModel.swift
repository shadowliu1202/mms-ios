import Factory
import Foundation
import shared

@Observable
class NewEmailConfirmationModel: EventPublisher<NewEmailConfirmationModel.Event> {
    enum Event {
        case underMaintenance, emailSendLimitExceeded, success
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.profileSetNewEmailAdapter) private var profileAdapter

    func validate(email: String) {
        asyncScheduler.create { [unowned self] in
            do {
                try await profileAdapter.validateNewEmail(email: email)
                publisher = .event(.success)
            } catch let nsError as NSError {
                switch nsError.kotlinException {
                case let exception as OtpRequestException:
                    switch onEnum(of: exception) {
                    case .serviceUnavailableException:
                        publisher = .event(.underMaintenance)
                    case .exceedLimitException:
                        publisher = .event(.emailSendLimitExceeded)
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
