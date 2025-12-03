import Foundation
import KMPNativeCoroutinesAsync
import shared

final class ImageAdapter {
    private let appService: ImageAppService

    init(brandModule: BrandModule) {
        appService = brandModule.image()
    }

    func upload(data: Data) async throws -> UploadedImage {
        try await asyncFunction(for: appService.upload(fileSource: .init(data: data)))
    }
}
