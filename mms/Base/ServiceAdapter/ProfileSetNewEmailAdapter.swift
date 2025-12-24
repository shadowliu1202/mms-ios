import KMPNativeCoroutinesAsync
import KMPNativeCoroutinesCombine
import Combine
import shared

class ProfileSetNewEmailAdapter {
    private let profileService: ProfileSetNewEmailAppService

    init(profileService: ProfileSetNewEmailAppService) {
        self.profileService = profileService
    }
    
    func validateNewEmail(email: String, resetToken: String? = nil) async throws {
        try await asyncFunction(for: profileService.validateNewEmail(email: email, resetToken: resetToken))
    }

    func resendOtp() async throws {
        try await asyncFunction(for: profileService.resendOtp())
    }

    func verifyOtp(otp: String) async throws {
        try await asyncFunction(for: profileService.verifyOtp(otp: otp))
    }
}
