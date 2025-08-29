import Foundation
import shared

class ConfigurationService: BaseConfig {
    let userDefault: UserDefaults
    let brandConfig: BrandConfiguration

    init(userDefault: UserDefaults, brandConfig: BrandConfiguration) {
        self.userDefault = userDefault
        self.brandConfig = brandConfig
    }

    func accountLocale() -> SupportLocale {
        let culture = userDefault.string(forKey: UserDefaults.playerLocale) ?? brandConfig.defaultLocale.cultureCode
        return SupportLocaleCompanion.shared.create(language: culture)
    }
}
