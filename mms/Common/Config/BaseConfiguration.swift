import Foundation

enum BuildEnvironment {
    case qat, staging, production
}

struct BaseConfiguration {
    init(environment: String) {
        self.environment = BaseConfiguration.convert(environment)

        #if DEBUG
            isDebug = true
        #else
            isDebug = false
        #endif
    }

    let environment: BuildEnvironment
    let isDebug: Bool

    private static func convert(_ environment: String) -> BuildEnvironment {
        switch environment {
        case "QAT":
            .qat
        case "STG":
            .staging
        case "PROD":
            .production
        default:
            fatalError("Unsupported environment: \(environment)")
        }
    }
}

extension BaseConfiguration{
    static func create() -> BaseConfiguration {
        BaseConfiguration(environment: EnvironmentUtils.infoForKey("Environment")!)
    }
}
