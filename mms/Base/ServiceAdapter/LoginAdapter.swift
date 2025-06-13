import Combine
import Foundation
import KMPNativeCoroutinesAsync
import KMPNativeCoroutinesCombine
import shared

class LoginAdapter {
    private let appService: PasswordLoginAppService
    private let contextConfiguration: ContextConfiguration
    init(brandModule: BrandModule, contextConfiguration: ContextConfiguration) {
        self.appService = brandModule.passwordLogin()
        self.contextConfiguration = contextConfiguration
    }

    func getAuthorizeCaptcha() -> String {
        return appService.getAuthorizeCaptcha(host: contextConfiguration.host).url
    }

    func observeLoginStatus() -> AnyPublisher<LoginStatus, any Error> {
        return createPublisher(for: appService.observeLoginStatus()).eraseToAnyPublisher()
    }

    func login(account: String, password: String, captcha: String?) async throws -> LoginDto.LoginPlayer {
        try await asyncFunction(for: appService.login(account: account, password: password, captcha: captcha))
    }
}
