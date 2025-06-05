import Factory
import Foundation
import shared

class ResetPassword: ComposeObservableObject<ResetPassword.Event> {
    enum Event {
        case resetSuccess, navToError
    }

    enum PasswordVerification {
        case errorFormat, notMatch, isEmpty, valid
    }

    @Injected(\.asyncScheduler) private var asyncScheduler
    @Injected(\.resetPasswordAdapter) private var resetPasswordAdapter

    @Published var password: String? = nil {
        didSet { verification = verifyPasswords() }
    }

    @Published var confirmPassword: String? = nil {
        didSet { verification = verifyPasswords() }
    }

    @Published var verification: PasswordVerification? = nil

    func reset(password: String) {
        asyncScheduler.create { [unowned self] in
            do {
                publisher =
                    try await resetPasswordAdapter.resetPassword(password: password)
                        ? .event(.resetSuccess) : .event(.navToError)
            } catch {
                publisher = .error(error)
            }
        }
    }

    private func verifyPasswords() -> PasswordVerification? {
        guard let password, let confirmPassword else { return nil }
        if password.isEmpty || confirmPassword.isEmpty {
            return .isEmpty
        } else if !UserPassword.Companion().verify(password: password) {
            return .errorFormat
        } else if password != confirmPassword {
            return .notMatch
        } else {
            return .valid
        }
    }
}
