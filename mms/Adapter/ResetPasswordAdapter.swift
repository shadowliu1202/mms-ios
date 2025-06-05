import Foundation
import KMPNativeCoroutinesAsync
import shared

protocol ResetPasswordAdapter {
    func forgetPassword(account: Account) async throws
        -> ResetPasswordDto.ResetPasswordRequestStatus
    func verifyResetOtp(otp: String) async throws -> ResetPasswordDto.VerifyStatus
    func resetPassword(password: String) async throws -> Bool
    func resendOtp() async throws -> ResetPasswordDto.ResendStatus
}

final class ResetPasswordAdapterImpl: ResetPasswordAdapter {
    private let appService: ResetPasswordAppService

    init(brandModule: BrandModule) {
        appService = brandModule.resetPassword()
    }

    func forgetPassword(account: Account) async throws
        -> ResetPasswordDto.ResetPasswordRequestStatus
    {
        try await asyncFunction(for: appService.forgetPassword(account: account))
    }

    func verifyResetOtp(otp: String) async throws -> ResetPasswordDto.VerifyStatus {
        try await asyncFunction(for: appService.verifyResetOtp(otp: otp))
    }

    func resetPassword(password: String) async throws -> Bool {
        try await asyncFunction(for: appService.resetPassword(password: password)).boolValue
    }

    func resendOtp() async throws -> ResetPasswordDto.ResendStatus {
        try await asyncFunction(for: appService.resendOtp())
    }
}
