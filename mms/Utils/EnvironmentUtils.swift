import Foundation
import shared

class EnvironmentUtils {
    private init() {}
}

extension EnvironmentUtils {
    static func infoForKey(_ key: String) -> String? {
        (Bundle.main.infoDictionary?[key] as? String)
    }
}
