import Foundation
import Factory

@Observable
class ForgetPasswordRequestModel: EventPublisher<ForgetPasswordRequestModel.Event> {
    enum Event {
        case underMaintenance, reachedSendLimit, success(identity:String)
    }
    
    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.resetPasswordAdapter) private var resetPasswordAdapter
    
    func requestOtp(identity: String) {
        asyncScheduler.create { [unowned self] in
            do {
                switch  try await resetPasswordAdapter.forgetPassword(account: identity){
                    
                case .success:
                    publisher = .event(.success(identity: identity))
                case .overOtpDailyLimit:
                    publisher = .event(.reachedSendLimit)
                case .otpMaintenance:
                    publisher = .event(.underMaintenance)
                case .verifyError:
                    //TODO: REMOVE
                    break
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
