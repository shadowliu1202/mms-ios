import Foundation
import shared

extension BrandConfiguration {
    static func create(_ baseConfiguration: BaseConfiguration) -> BrandConfiguration {
        BrandConfiguration(
            buildEnvironment: baseConfiguration.environment,
            defaultLocale: Vietnam(),
            apiHosts: [EnvironmentUtils.infoForKey("PortalHost")!, EnvironmentUtils.infoForKey("PortalHostBackup")!],
            downloadHosts: [],
            webHosts: [EnvironmentUtils.infoForKey("WebHost")!]
        )
    }
}
