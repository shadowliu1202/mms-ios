import Foundation
import KMPNativeCoroutinesAsync
import shared

final class RegisterAdapter {
    private let appService: RegisterAppService

    init(brandModule: BrandModule) {
        appService = brandModule.register()
    }

    func register(account: UserAccount, password: UserPassword, branchLocation: PlatformInfo.BranchLocation) async throws {
        try await asyncFunction(for: appService.register(account: account, password: password, branchLocation: branchLocation))
    }

    func resendRegisterOtp() async throws {
        try await asyncFunction(for: appService.resendRegisterOtp())
    }

    func verifyRegistration(otp: String) async throws {
        try await asyncFunction(for: appService.verifyRegistration(otp: otp))
    }
}
