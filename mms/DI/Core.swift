import Factory
import Foundation
import shared

extension Container {
    var asyncScheduler: Factory<AsyncSchedulerFactory> {
        self { TaskAsyncSchedulerFactory() }.singleton
    }

    var baseConfiguration: Factory<BaseConfiguration> {
        self { BaseConfiguration.create() }.singleton
    }

    var brandConfiguration: Factory<BrandConfiguration> {
        self { BrandConfiguration.create(self.baseConfiguration()) }.singleton
    }

    var networkConfig: Factory<NetworkConfig> {
        self {
            let candidate = NetworkConfigUtil(
                portalHosts: self.brandConfiguration().apiHosts,
                updateHosts: self.brandConfiguration().downloadHosts
            ).checkHosts()

            return NetworkConfigImpl(
                self.baseConfiguration().isDebug,
                candidate.updateHost,
                candidate.portalHost
            )
        }.singleton
    }

    var userDefaults: Factory<UserDefaults> {
        self { UserDefaults.standard }.singleton
    }

    var uiConfiguration: Factory<UiConfiguration> {
        self { UiConfiguration(baseConfiguration: self.baseConfiguration()) }.singleton
    }

    var contextConfiguration: Factory<ContextConfiguration> {
        let userDefaults = userDefaults()
        let brandConfiguration = brandConfiguration()
        let cachedLocale = userDefaults.string(forKey: UserDefaults.playerLocale) ?? brandConfiguration.defaultLocale.cultureCode
        return self { ContextConfiguration(
            userLocale: SupportLocaleCompanion.shared.create(language: cachedLocale),
            networkConfig: self.networkConfig(),
            baseConfig: self.baseConfiguration()
        ) }
    }

    var httpCookieUtils: Factory<HttpCookiesUtils> {
        self {
            HttpCookiesUtils(
                networkConfig: self.networkConfig(),
                ktorClient: self.brandModule().httpClient()
            )
        }.singleton
    }

    var asyncImageCookieManager: Factory<AsyncImageCookieManager> {
        self {
            AsyncImageCookieManager(
                networkConfig: self.networkConfig(),
                cookieStorage: HTTPCookieStorage.shared,
                ktorClient: self.brandModule().httpClient()
            )
        }.singleton
    }
}

private final class NetworkConfigImpl: NetworkConfig {
    let debug: Bool
    let downloadHost: String
    let host: String

    init(_ debug: Bool, _ downloadHost: String, _ host: String) {
        self.debug = debug
        self.downloadHost = downloadHost
        self.host = host
    }
}

extension UserDefaults {
    static let playerLocale = "playerLocale"
}
