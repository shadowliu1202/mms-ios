import Foundation
import SwiftUI

struct Navigator {
    let append: (any Hashable) -> Void
    let popToRoot: () -> Void
    let popBack: () -> Void
}

struct NavigatorKey: EnvironmentKey {
    static var defaultValue: Navigator = .init(append: { _ in }, popToRoot: {}, popBack: {})
}

extension EnvironmentValues {
    var navigator: Navigator {
        get { self[NavigatorKey.self] }
        set { self[NavigatorKey.self] = newValue }
    }
}

extension View {
    func onNavigator(_ append: @escaping (any Hashable) -> Void, _ popToRoot: @escaping () -> Void, _ popBack: @escaping () -> Void) -> some View {
        environment(\.navigator, Navigator(append: append, popToRoot: popToRoot, popBack: popBack))
    }
}
