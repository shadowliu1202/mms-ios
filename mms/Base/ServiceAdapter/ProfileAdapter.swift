import KMPNativeCoroutinesAsync
import shared

class ProfileAdapter {
    private let profileService: ProfileAppService

    init(profileService: ProfileAppService) {
        self.profileService = profileService
    }

    func securityVerify(password: String) async throws -> Bool {
        try await asyncFunction(for: profileService.securityVerify(password: password)).boolValue
    }

    func getMemberDetails() async throws -> MemberDetails {
        try await asyncFunction(for: profileService.getMemberDetails())
    }

    @available(*, deprecated, message: "use submitKyc by UploadedImage instead")
    func submitKyc(cardFrontSource: FileSource, cardBackSource: FileSource?, selfieSource: FileSource) async throws {
        try await asyncFunction(
            for: profileService.submitKyc(
                cardFrontSource: cardFrontSource,
                cardBackSource: cardBackSource,
                selfieSource: selfieSource
            )
        )
    }
    
    func submitKyc(cardFrontSource: UploadedImage, cardBackSource: UploadedImage?, selfieSource: UploadedImage) async throws {
        try await asyncFunction(
            for: profileService.submitKyc(
                cardFrontSource: cardFrontSource,
                cardBackSource: cardBackSource,
                selfieSource: selfieSource
            )
        )
    }

    func getMerchantKycInfo() async throws -> MerchantKyc {
        try await asyncFunction(for: profileService.getMerchantKycInfo())
    }

    func syncMerchantKyc() async throws {
        try await asyncFunction(for: profileService.syncMerchantKyc())
    }

    func validateOldIdentity(accountType: AccountType) async throws {
        try await asyncFunction(for: profileService.validateOldIdentity(accountType: accountType))
    }

    func validateNewIdentity(identity: String) async throws {
        try await asyncFunction(for: profileService.validateNewIdentity(identity: identity))
    }

    func resendOtp() async throws {
        try await asyncFunction(for: profileService.resendOtp())
    }

    func verifyOtp(otp: String) async throws {
        try await asyncFunction(for: profileService.verifyOtp(otp: otp))
    }
}
