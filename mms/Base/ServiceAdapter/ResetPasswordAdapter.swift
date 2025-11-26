import Foundation
import KMPNativeCoroutinesAsync
import shared

final class ResetPasswordAdapter {
    private let appService: ResetPasswordAppService

    init(brandModule: BrandModule) {
        appService = brandModule.resetPassword()
    }

    func resetPassword(accountType: AccountType) async throws {
        try await asyncFunction(for: appService.resetPassword(accountType: accountType))
    }

    func verifyOtp(otp: String) async throws {
        try await asyncFunction(for: appService.verifyOtp(otp: otp))
    }

    func setPassword(password: String) async throws {
        try await asyncFunction(for: appService.setPassword(password: password))
    }

    func resendOtp() async throws {
        try await asyncFunction(for: appService.resendOtp())
    }
}
