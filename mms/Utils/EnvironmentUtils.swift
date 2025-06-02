import Foundation
import shared

class EnvironmentUtils {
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
