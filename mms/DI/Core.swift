import Factory
import shared

extension Container {
    var networkConfig: Factory<NetworkConfig> {
        self { EnviromentUtils.networkConfig() }.singleton
    }
}
