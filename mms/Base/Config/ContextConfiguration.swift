import Factory
import Foundation
import shared

struct ContextConfiguration {
    let configrationService: ConfigurationService
    let networkConfig: NetworkConfig
    let baseConfig: BaseConfiguration
    var userLocale: SupportLocale {
        configrationService.accountLocale()
    }

    var host: String { networkConfig.host }

    var timeZone: TimeZone {
        switch onEnum(of: userLocale) {
        case .china:
            TimeZone(secondsFromGMT: 28800)! // 60 * 60 * 8
        case .vietnam:
            TimeZone(secondsFromGMT: 25200)! // 60 * 60 * 7
        case .philippines:
            TimeZone(secondsFromGMT: 28800)! // 60 * 60 * 8
        }
    }
}
