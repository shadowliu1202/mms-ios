import Foundation
import shared

extension BrandConfiguration {
    static func create(_ baseConfiguration: BaseConfiguration) -> BrandConfiguration {
        BrandConfiguration(
            buildEnvironment: baseConfiguration.environment,
            defaultLocale: Vietnam(),
            apiHosts: [EnvironmentUtils.get(by: .portalHost), EnvironmentUtils.get(by: .portalHostBackup)],
            downloadHosts: [],
            webHosts: [EnvironmentUtils.get(by: .webHost)]
        )
    }
}
