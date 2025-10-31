import Combine
import Foundation
import KMPNativeCoroutinesAsync
import KMPNativeCoroutinesCombine
import shared

class LoginAdapter {
    private let appService: PasswordLoginAppService
    private let otpService: OtpLoginAppService
    private let contextConfiguration: ContextConfiguration
    init(brandModule: BrandModule, contextConfiguration: ContextConfiguration) {
        self.appService = brandModule.passwordLogin()
        self.otpService = brandModule.otpLogin()
        self.contextConfiguration = contextConfiguration
    }

    func getAuthorizeCaptcha() -> URL {
        return URL(string: appService.getAuthorizeCaptcha().url)!
    }

    func observeLoginStatus() -> AnyPublisher<LoginStatus, any Error> {
        return createPublisher(for: appService.observeLoginStatus()).eraseToAnyPublisher()
    }

    func login(account: String, password: String, captcha: String?) async throws {
        try await asyncFunction(for: appService.login(account: account, password: password, captcha: captcha))
    }

    func requestOtp(account: Account) async throws -> LoginDto.OtpRequestStatus {
        try await asyncFunction(for: otpService.requestOtp(account: account))
    }
    
    func resendOtp() async throws -> LoginDto.OtpResendStatus {
        try await asyncFunction(for: otpService.resendOtp())
    }

    func login(otp: String) async throws  {
        try await asyncFunction(for: otpService.login(otp: otp))
    }
}
