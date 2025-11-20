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

    func submitKyc(cardFrontSource: FileSource, cardBackSource: FileSource?, selfieSource: FileSource) async throws {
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
}
