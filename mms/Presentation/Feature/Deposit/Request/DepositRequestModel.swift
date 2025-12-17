import Factory
import Foundation
import shared

@Observable
class DepositRequestModel: EventPublisher<DepositRequestModel.Event> {
    enum Event {
        case success(PaymentInfo)
        case exceededLimit
        
    }
    
    @ObservationIgnored @Injected(\.networkConfig) private var networkConfig
    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.depositAdapter) private var depositAdapter
    @ObservationIgnored @Injected(\.contextConfiguration) private var contextConfiguration
    

    func request(method: DepositMethod, amount: Decimal) {
        asyncScheduler.create { [unowned self] in
            do {
                let info = try await depositAdapter.requestDeposit(
                    method: method,
                    amount: FiatFactory.shared.create(supportLocale: contextConfiguration.userLocale, amount: amount.description)
                )
                
                publisher = .event(.success(info))
            }  catch let nsError as NSError {
                switch nsError.kotlinException {
                case _ as DepositRequestException.RateLimitExceededException:
                    publisher = .event(.exceededLimit)

                default:
                    publisher = .error(nsError)
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
