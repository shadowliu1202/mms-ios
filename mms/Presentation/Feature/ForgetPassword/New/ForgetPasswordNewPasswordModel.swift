import Foundation
import Factory
import shared

@Observable
class ForgetPasswordNewPasswordModel: EventPublisher<ForgetPasswordNewPasswordModel.Event> {
    enum Event {
        case failure, success
    }
    enum PasswordVerification {
        case empty, formatError, valid
    }
    enum PasswordConfirmVerification {
        case empty, notEqual, valid
    }
    
    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.resetPasswordAdapter) private var resetPasswordAdapter
    
    var password: String?
    var passwordVerification: PasswordVerification? {
        guard let password else { return nil }
        if password.isEmpty { return .empty }

        if !UserPassword.companion.verify(password: password) {
            return .formatError
        }

        return .valid
    }

    var confirmPassword: String?

    var confirmPasswordVerification: PasswordConfirmVerification? {
        guard let confirmPassword else { return nil }
        if confirmPassword != password { return .notEqual }
        return .valid
    }
    
    func changePassword(password: String) {
        asyncScheduler.create { [unowned self] in
            do {
                try await resetPasswordAdapter.resetPassword(password: password)
            
                publisher = .event(.success)
            }  catch let nsError as NSError {
                switch nsError.kotlinException {
                case _ as FlowException:
                    publisher = .event(.failure)

                default:
                    publisher = .error(nsError)
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
