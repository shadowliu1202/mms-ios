import Foundation
import KMPNativeCoroutinesAsync
import shared

final class ForgetPasswordAdapter {
    private let appService: ForgetPasswordAppService

    init(brandModule: BrandModule) {
        appService = brandModule.forgetPassword()
    }

    func forgetPassword(account: String) async throws {
        try await asyncFunction(for: appService.forgetPassword(account: account))
    }

    func verifyResetOtp(otp: String) async throws {
        try await asyncFunction(for: appService.verifyResetOtp(otp: otp))
    }

    func resetPassword(password: String) async throws {
        try await asyncFunction(for: appService.resetPassword(password: password))
    }

    func resendOtp() async throws {
        try await asyncFunction(for: appService.resendOtp())
    }
}
