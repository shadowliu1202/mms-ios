import Factory
import Foundation
import shared

struct ContextConfiguration {
    let userLocale: SupportLocale
    let networkConfig: NetworkConfig
    let baseConfig: BaseConfiguration
    var host: String { networkConfig.host }
}
