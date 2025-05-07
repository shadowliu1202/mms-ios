import Foundation

class EnviromentUtils{
    private init() {}
}

extension EnviromentUtils{
    static func host () -> String{
        ProcessInfo.processInfo.environment["host"]!
    }
    
    static func appName() -> String{
        infoForKey("AppTest") ?? ""
    }
    
    static private func infoForKey(_ key: String) -> String? {
            return (Bundle.main.infoDictionary?[key] as? String)
     }
}
