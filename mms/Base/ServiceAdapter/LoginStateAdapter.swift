import Combine
import Foundation
import KMPNativeCoroutinesAsync
import KMPNativeCoroutinesCombine
import shared

class LoginStateAdapter {
    private let appService: LoginStateAppService
    init(brandModule: BrandModule) {
        self.appService = brandModule.loginState()
    }

    func isLogin() async throws -> Bool {
        return try await createPublisher(for: appService.isLogin()).firstOrThrow().boolValue
    }

    func observeLogin() -> AnyPublisher<Bool, Never> {
        return createPublisher(for: appService.isLogin())
            .assertNoFailure()
            .map { data in data.boolValue }
            .eraseToAnyPublisher()
    }

    func logout() async throws {
        try await asyncFunction(for: appService.logout())
    }
}
