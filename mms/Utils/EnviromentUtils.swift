import Foundation
import shared

class EnviromentUtils {
    private init() {}
}

extension EnviromentUtils {
    private static func infoForKey(_ key: String) -> String? {
        return (Bundle.main.infoDictionary?[key] as? String)
    }

    static func networkConfig() -> NetworkConfig {
        #if DEBUG
            NetworkConfigStub(true, infoForKey("PortalHost") ?? "", infoForKey("PortalHost") ?? "")
        #else
            NetworkConfigStub(false, infoForKey("PortalHost")!, infoForKey("PortalHost")!)
        #endif
    }
}

private final class NetworkConfigStub: NetworkConfig {
    let debug: Bool
    let downloadHost: String
    let host: String

    init(_ debug: Bool, _ downloadHost: String, _ host: String) {
        self.debug = debug
        self.downloadHost = downloadHost
        self.host = host
    }
}
