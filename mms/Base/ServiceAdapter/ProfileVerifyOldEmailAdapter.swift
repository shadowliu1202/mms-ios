import KMPNativeCoroutinesAsync
import KMPNativeCoroutinesCombine
import Combine
import shared

class ProfileVerifyOldEmailAdapter {
    private let profileService: ProfileResetEmailAppService

    init(profileService: ProfileResetEmailAppService) {
        self.profileService = profileService
    }
    
    func validateProfileEmail() async throws {
        try await asyncFunction(for: profileService.validateProfileEmail())
    }

    func resendOtp() async throws {
        try await asyncFunction(for: profileService.resendOtp())
    }

    func verifyOtp(otp: String) async throws {
        try await asyncFunction(for: profileService.verifyOtp(otp: otp))
    }
}
