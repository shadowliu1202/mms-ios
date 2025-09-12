import Factory
import Foundation
import shared

@Observable
class ResetPassword: EventPublisher<ResetPassword.Event> {
    enum Event {
        case resetSuccess, navToError
    }

    enum PasswordVerification {
        case errorFormat, notMatch, isEmpty, valid
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.resetPasswordAdapter) private var resetPasswordAdapter

    var password: String?
    var confirmPassword: String?
    var verification: PasswordVerification? {
        guard let password, let confirmPassword else { return nil }
        return if password.isEmpty || confirmPassword.isEmpty {
            .isEmpty
        } else if !UserPassword.Companion().verify(password: password) {
            .errorFormat
        } else if password != confirmPassword {
            .notMatch
        } else {
            .valid
        }
    }

    func reset(password: String) {
        asyncScheduler.create { [unowned self] in
            do {
                publisher = try await resetPasswordAdapter.resetPassword(password: password) ? .event(.resetSuccess) : .event(.navToError)
            } catch {
                publisher = .error(error)
            }
        }
    }
}
