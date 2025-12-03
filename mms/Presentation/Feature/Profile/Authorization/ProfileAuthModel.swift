import Combine
import Factory
import Foundation
import shared

@Observable
class ProfileAuthModel: EventPublisher<ProfileAuthModel.Event> {
    enum Event { case verified, wrongPassword, kickOut }

    @ObservationIgnored @Injected(\.profileAdapter) private var profileAdapter

    private(set) var hasSecureAccess: Bool = false

    private var cancellables = Set<AnyCancellable>()

    override init() {
        super.init()
        profileAdapter.hasSecureAccess()
            .sink { self.hasSecureAccess = $0 }
            .store(in: &cancellables)
    }

    func verify(password: String) {
        Task {
            do {
                try await profileAdapter.grantSecureAccess(password: password)
                publisher = .event(.verified)
            } catch let nsError as NSError {
                switch nsError.kotlinException {
                case let exception as ProfileAuthException:
                    switch onEnum(of: exception) {
                    case .failureException:
                        publisher = .event(.wrongPassword)
                    case .limitExceededException:
                        publisher = .event(.kickOut)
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
