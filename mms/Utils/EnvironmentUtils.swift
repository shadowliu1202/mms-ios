import Foundation
import shared

class EnvironmentUtils {
    @XCConfigValue(key: "Brand Provider")
    static var provider: String

    private init() {}

    enum Key: String {
        case environment = "Environment",
             webHost = "WebHost",
             portalHost = "PortalHost",
             portalHostBackup = "PortalHostBackup"
    }
}

extension EnvironmentUtils {
    static func get(by key: EnvironmentUtils.Key) -> String {
        Bundle.main.infoDictionary?[key.rawValue] as! String
    }
}
