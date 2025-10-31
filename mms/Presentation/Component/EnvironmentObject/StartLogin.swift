import SwiftUI

struct StartLogin {
    typealias Action = () -> Void
    let action: Action
    func callAsFunction() {
        action()
    }
}

struct StartLoginKey: EnvironmentKey {
    static var defaultValue: StartLogin = .init {}
}

extension EnvironmentValues {
    var startLogin: StartLogin {
        get { self[StartLoginKey.self] }
        set { self[StartLoginKey.self] = newValue }
    }
}

extension View {
    func onStartLogin(_ action: @escaping StartLogin.Action) -> some View {
        environment(\.startLogin, .init(action: action))
    }
}
