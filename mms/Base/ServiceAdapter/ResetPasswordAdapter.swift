import Foundation
import KMPNativeCoroutinesAsync
import shared

final class ResetPasswordAdapter {
    private let appService: ResetPasswordAppService

    init(brandModule: BrandModule) {
        appService = brandModule.resetPassword()
    }

    func forgetPassword(account: String) async throws -> ResetPasswordDto.ResetPasswordRequestStatus {
        try await asyncFunction(for: appService.forgetPassword(account: account))
    }

    func verifyResetOtp(otp: String) async throws -> ResetPasswordDto.VerifyStatus {
        try await asyncFunction(for: appService.verifyResetOtp(otp: otp))
    }

    func resetPassword(password: String) async throws {
        try await asyncFunction(for: appService.resetPassword(password: password))
    }

    func resendOtp() async throws -> ResetPasswordDto.ResendStatus {
        try await asyncFunction(for: appService.resendOtp())
    }
}
