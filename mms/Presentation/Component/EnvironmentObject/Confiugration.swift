import Foundation
import shared
import SwiftUI

struct Confiugration {
    let accountLocale: SupportLocale
    let timeZone: TimeZone
}

struct ConfiugrationKey: EnvironmentKey {
    static var defaultValue: Confiugration = .init(accountLocale: China(), timeZone: TimeZone.current)
}

extension EnvironmentValues {
    var configuraiton: Confiugration {
        get { self[ConfiugrationKey.self] }
        set { self[ConfiugrationKey.self] = newValue }
    }
}

extension View {
    func onConfig(config: ContextConfiguration) -> some View {
        environment(\.configuraiton, Confiugration(accountLocale: config.userLocale, timeZone: config.timeZone))
    }
}
