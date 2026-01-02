import Combine
import Foundation
import KMPNativeCoroutinesAsync
import KMPNativeCoroutinesCombine
import shared

class LoginStateAdapter {
    private let appService: LoginStateAppService
    init(brandModule: BrandModule) {
        appService = brandModule.loginState()
    }

    func confirmTerms() async throws {
        try await asyncFunction(for: appService.confirmTerms())
    }

    func isLogin() async throws -> Bool {
        try await createPublisher(for: appService.isLogin()).firstOrThrow() is PlayerIdentity.Member
    }

    func observeLogin() -> AnyPublisher<PlayerIdentity, Never> {
        createPublisher(for: appService.isLogin())
            .assertNoFailure()
            .eraseToAnyPublisher()
    }

    func logout() async throws {
        try await asyncFunction(for: appService.logout())
    }
    
    func updatePassword(password: UserPassword) async throws {
        try await asyncFunction(for: appService.updatePassword(password: password))
    }
}
