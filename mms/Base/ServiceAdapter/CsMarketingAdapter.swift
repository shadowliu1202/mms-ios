import Foundation
import KMPNativeCoroutinesAsync
import shared

class CsMarketingAdapter {
    private let appService: CsMarketingAppService

    init(appService: CsMarketingAppService) {
        self.appService = appService
    }

    func getAdvertisement() async throws -> [CsAdvertisement] {
        try await asyncFunction(for: appService.getAdvertisement())
    }
}
