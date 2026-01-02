import Foundation
import Factory
import shared

@Observable
class PasswordExpiredModel: EventPublisher<PasswordExpiredModel.Event> {
    enum Event {
        case success
    }
    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.loginStateAdapter) private var loginStateAdapter
    
    func changePassword(password: String) {
        asyncScheduler.create { [unowned self] in
            do {
                try await loginStateAdapter.updatePassword(password: .init(value: password))
            
                publisher = .event(.success)
            } catch {
                publisher = .error(error)
            }
        }
    }
}
