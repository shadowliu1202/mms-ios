import Foundation
import shared
import KMPNativeCoroutinesAsync

protocol PortalAdapter {
    func getCommonOtpStatus() async throws -> Portal.OtpStatus
    func getPortalStatus() async throws -> Portal.Maintenance
    func getCustomerServiceEmail() async throws -> String
    func checkAndroidUpdateVersion(localVersion: Version) async throws -> PortalDto.OnlineVersion
    func getPlatformInfo() async throws -> PlatformInfo
}

final class PortalAdapterImpl: PortalAdapter {
    private let appService: PortalAppService

    init(brandModule: BrandModule) {
        appService = brandModule.portal()
    }
    func getCommonOtpStatus() async throws -> Portal.OtpStatus {
        try await  asyncFunction(for: appService.getCommonOtpStatus())
    }
    
    func getPortalStatus() async throws -> Portal.Maintenance {
        try await asyncFunction(for: appService.getPortalStatus())
    }
    
    func getCustomerServiceEmail() async throws -> String {
        try await asyncFunction(for: appService.getCustomerServiceEmail())
    }
    
    func checkAndroidUpdateVersion(localVersion: Version) async throws -> PortalDto.OnlineVersion {
        try await asyncFunction(for: appService.checkAndroidUpdateVersion(localVersion: localVersion))
    }
    
    func getPlatformInfo() async throws -> PlatformInfo {
        try await asyncFunction(for: appService.getPlatformInfo())
    }
}
