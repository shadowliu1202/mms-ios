import Foundation
import Factory
import shared

@Observable
class ResetNewPasswordModel: EventPublisher<ResetNewPasswordModel.Event> {
    enum Event {
        case failure, success
    }
    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.resetPasswordAdapter) private var resetPasswordAdapter
    
    func changePassword(password: String) {
        asyncScheduler.create { [unowned self] in
            do {
                try await resetPasswordAdapter.setPassword(password: password)
            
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
