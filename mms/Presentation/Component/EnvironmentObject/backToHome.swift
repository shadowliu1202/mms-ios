import SwiftUI

struct BackToHome {
    typealias Action = () -> Void
    let action: Action
    func callAsFunction() {
        action()
    }
}

struct BackToHomeKey: EnvironmentKey {
    static var defaultValue: BackToHome = BackToHome {  }
}

extension EnvironmentValues {
    var backToHome: BackToHome {
        get { self[BackToHomeKey.self] }
        set { self[BackToHomeKey.self] = newValue }
    }
}

extension View {
    func onBackToHome(_ action: @escaping BackToHome.Action) -> some View {
        environment(\.backToHome, BackToHome(action: action))
    }
}
