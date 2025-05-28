import Foundation
import shared

struct UiConfiguration {
    init(baseConfiguration: BaseConfiguration) {
        enableAutoUpdate = switch baseConfiguration.environment {
        case .qat:
            false
        case .staging, .production:
            true
        }

        showForceChinese = baseConfiguration.isDebug || baseConfiguration.environment == .qat
        showRegisterAutoVerifyToggle = baseConfiguration.environment == .qat
    }

    let enableAutoUpdate: Bool
    let showForceChinese: Bool
    let showRegisterAutoVerifyToggle: Bool
}
