import Combine
import Factory
import Foundation
import shared

class LoginViewModel: ComposeObservableObject<LoginViewModel.Event> {
    struct State {
        var account: String? = nil
        var password: String? = nil
        var loginError: LoginException? = nil
        var captchaText: String? = nil
        var isCaptchaEnabled: Bool = false
        var isAllowLogin: Bool { isValidAccount() && isValidPassword() && isValidCaptcha() && !inProgress }
        var isRememberMe: Bool = false
        var captchaUrl: String? = nil
        var countDownSecond: Int? = nil
        var inProgress: Bool = false

        private func isValidAccount() -> Bool {
            account?.isEmpty == false
        }

        private func isValidPassword() -> Bool {
            password?.isEmpty == false
        }

        private func isValidCaptcha() -> Bool {
            (isCaptchaEnabled && captchaText?.isEmpty == false) || !isCaptchaEnabled
        }
    }

    enum Event {
        case loginSuccess(SupportLocale, LoginDto.DefaultProductType?)
        case serviceDown
    }

    @Published var state = State()
    @ObservationIgnored @Injected(\.asyncImageCookieManager) private var asyncImageCookieManager
    @ObservationIgnored @Injected(\.loginAdapter) private var loginAdapter
    private var cancellables = Set<AnyCancellable>()

    override init() {
        super.init()
        loginAdapter.observeLoginStatus()
            .receive(on: DispatchQueue.main)
            .assertNoFailure()
            .sink { [unowned self] status in
                state.isCaptchaEnabled = status.needCaptcha
                state.captchaUrl = loginAdapter.getAuthorizeCaptcha()
                if let lockedUntil = status.lockedUntil {
                    state.countDownSecond = Int(lockedUntil.toDate().timeIntervalSince(Date()).rounded())
                }
            }
            .store(in: &cancellables)
        if let account = UserDefaults.standard.string(forKey: "remeberAccount") {
            state.isRememberMe = true
            state.account = account
        }
    }

    func login() {
        Task { @MainActor [unowned self] in
            do {
                state.inProgress = true
                let playerData = try await loginAdapter.login(account: state.account!, password: state.password!, captcha: state.captchaText)
                rememberAccountIfNeeded()
                try await asyncImageCookieManager.syncCookies()
                publisher = .event(.loginSuccess(playerData.playerLocale, playerData.defaultProductType))
                state.inProgress = false
            } catch {
                state.inProgress = false
                guard let loginFail = error as? LoginWarningException else {
                    publisher = .error(error)
                    return
                }
                switch loginFail {
                case let error as LoginException:
                    state.loginError = error
                case is InvalidPlatformException:
                    publisher = .event(.serviceDown)
                default:
                    fatalError("Should not reach here.")
                }
            }
        }
    }

    private func rememberAccountIfNeeded() {
        UserDefaults.standard.set(state.isRememberMe ? state.account : nil, forKey: "remeberAccount")
    }
}
