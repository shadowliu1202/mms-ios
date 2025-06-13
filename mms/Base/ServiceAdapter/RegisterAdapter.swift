import Foundation
import KMPNativeCoroutinesAsync
import shared

protocol RegisterAdapter {
    func register(account: UserAccount, password: UserPassword, locale: SupportLocale) async throws -> RegisterDto.RequestRegisterStatus
    func resendRegisterOtp() async throws -> RegisterDto.OtpResendStatus
    func verifyRegistration(otp: String) async throws -> RegisterDto.OtpVerifyStatus
    func verifyRegistration(accountIdentify: String, accountPassword: String) async throws
}

final class RegisterAdapterImpl: RegisterAdapter {
    private let appService: RegisterAppService

    init(brandModule: BrandModule) {
        appService = brandModule.register()
    }

    func register(account: UserAccount, password: UserPassword, locale: any SupportLocale) async throws
        -> RegisterDto.RequestRegisterStatus
    {
        try await asyncFunction(for: appService.register(account: account, password: password, locale: locale))
    }

    func resendRegisterOtp() async throws -> RegisterDto.OtpResendStatus {
        try await asyncFunction(for: appService.resendRegisterOtp())
    }

    func verifyRegistration(otp: String) async throws -> RegisterDto.OtpVerifyStatus {
        try await asyncFunction(for: appService.verifyRegistration(otp: otp))
    }

    func verifyRegistration(accountIdentify: String, accountPassword: String) async throws {
        try await asyncFunction(for: appService.verifyRegistration(accountIdentify: accountIdentify, accountPassword: accountPassword))
    }
}
