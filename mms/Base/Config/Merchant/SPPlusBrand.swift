import Foundation
import shared
import UIKit
import DeviceKit

extension BrandConfiguration {
    static func create(_ baseConfiguration: BaseConfiguration) -> BrandConfiguration {
        let webHosts = ["https://appktovn.org/", "https://appkto.org/"]
        let downloadHosts = ["https://appktovn.org/", "https://appkto.org/"]
        let apiHosts = switch baseConfiguration.environment {
        case .qat:
            ["https://kto-qat-app-vn.pivotsite.com/", "https://kto-qat-app2-vn.pivotsite.com/"]
        case .staging:
            ["https://mobile.staging.support/", "https://mobile2.staging.support/"]
        case .production:
            ["https://ktovn.app/", "https://appktovn.com/"]
        }

        let userAgent = "spplus-ios/\(UIDevice.current.systemVersion) APPv\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "") (\(Device.current))"

        return .init(
            buildEnvironment: baseConfiguration.environment,
            defaultLocale: Vietnam(),
            apiHosts: apiHosts,
            downloadHosts: downloadHosts,
            webHosts: webHosts,
            userAgent: userAgent
        )
    }
}
