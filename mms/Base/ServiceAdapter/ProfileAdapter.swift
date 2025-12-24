import KMPNativeCoroutinesAsync
import KMPNativeCoroutinesCombine
import Combine
import shared

class ProfileAdapter {
    private let profileService: ProfileAppService

    init(profileService: ProfileAppService) {
        self.profileService = profileService
    }
    
    func hasSecureAccess() -> AnyPublisher<Bool, Never> {
        createPublisher(for: profileService.hasSecureAccess())
            .map(\.boolValue)
            .assertNoFailure()
            .eraseToAnyPublisher()
    }
    
    func grantSecureAccess(password: String) async throws  {
        try await asyncFunction(for: profileService.grantSecureAccess(password: password))
    }

    func getMemberDetails() async throws -> MemberDetails {
        try await asyncFunction(for: profileService.getMemberDetails())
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
}
