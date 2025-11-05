import Combine
import Factory
import Foundation

@Observable
class PasswordLoginModel: EventPublisher<PasswordLoginModel.Event> {
    enum Event {
        case invalidAccount, accountForbidden, loginLocked, success
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.loginAdapter) private var loginAdapter

    private var cancellables = Set<AnyCancellable>()
    private(set) var isCaptchaShown: Bool = false
    private(set) var lockUntil: Date? = nil

    func login(identity: String, password: String, captcha: String?) {
        asyncScheduler.create { [unowned self] in
            do {
                let result = try await loginAdapter.login(account: identity, password: password, captcha: captcha)

                switch result {
                case .success:
                    publisher = .event(.success)
                case .failure:
                    publisher = .event(.invalidAccount)
                case .suspended:
                    publisher = .event(.accountForbidden)
                case .tooManyAttempts:
                    publisher = .event(.loginLocked)
                }

            } catch {
                publisher = .error(error)
            }
        }
    }

    func initialize() {
        loginAdapter.observeLoginStatus()
            .sink { completion in
                switch completion {
                case .finished:
                    break
                case let .failure(error):
                    self.publisher = .error(error)
                }
            } receiveValue: { status in
                self.isCaptchaShown = status.needCaptcha
                self.lockUntil = status.lockedUntil?.toDate()
            }
            .store(in: &cancellables)
    }
}
