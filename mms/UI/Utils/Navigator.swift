import Foundation
import SwiftUI

struct Navigator {
    let append: (any Hashable) -> Void
    let popToRoot: () -> Void
}

struct NavigatorKey: EnvironmentKey {
    static var defaultValue: Navigator = Navigator(append: {_ in}, popToRoot: {})
}

extension EnvironmentValues {
    var navigator: Navigator {
        get { self[NavigatorKey.self] }
        set { self[NavigatorKey.self] = newValue }
    }
}

extension View {
    func onNavigator(_ append: @escaping (any Hashable) -> Void, _ popToRoot: @escaping () -> Void) -> some View {
        environment(\.navigator, Navigator(append: append, popToRoot: popToRoot))
    }
}
