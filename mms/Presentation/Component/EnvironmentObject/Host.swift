import Foundation
import shared
import SwiftUI

struct HostKey: EnvironmentKey {
    static var defaultValue: String = ""
}

extension EnvironmentValues {
    var host: String {
        get { self[HostKey.self] }
        set { self[HostKey.self] = newValue }
    }
}

extension View {
    func onHost(config: NetworkConfig) -> some View {
        environment(\.host, config.host)
    }
}
