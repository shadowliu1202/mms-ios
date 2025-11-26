import Foundation
import SwiftUI

struct Navigator {
    let append: (any Hashable) -> Void
    let popToRoot: () -> Void
    
    private let popBackImpl: (Int) -> Void
    
    init(append: @escaping (any Hashable) -> Void, popToRoot: @escaping () -> Void, popBack: @escaping (Int) -> Void) {
        self.append = append
        self.popToRoot = popToRoot
        self.popBackImpl = popBack
    }
    
    func popBack(_ count: Int = 1) {
        popBackImpl(count)
    }
}

struct NavigatorKey: EnvironmentKey {
    static var defaultValue: Navigator = .init(append: { _ in }, popToRoot: {}, popBack: { _ in})
}

extension EnvironmentValues {
    var navigator: Navigator {
        get { self[NavigatorKey.self] }
        set { self[NavigatorKey.self] = newValue }
    }
}

extension View {
    func onNavigator(_ append: @escaping (any Hashable) -> Void, _ popToRoot: @escaping () -> Void, _ popBack: @escaping (Int) -> Void) -> some View {
        environment(\.navigator, Navigator(append: append, popToRoot: popToRoot, popBack: popBack))
    }
}
