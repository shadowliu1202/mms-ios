import SwiftUI

struct BindingEnvironmentKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

extension EnvironmentValues {
    var isCsProcessing: Bool {
        get { self[BindingEnvironmentKey.self] }
        set { self[BindingEnvironmentKey.self] = newValue }
    }
}
