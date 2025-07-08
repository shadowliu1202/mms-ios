import SwiftUI

struct EnterCs {
    typealias Action = () -> Void
    let action: Action
    func callAsFunction() {
        action()
    }
}

struct EnterCsKey: EnvironmentKey {
    static var defaultValue: EnterCs = .init {}
}

extension EnvironmentValues {
    var enterCs: EnterCs {
        get { self[EnterCsKey.self] }
        set { self[EnterCsKey.self] = newValue }
    }
}

extension View {
    func onEnterCs(_ action: @escaping EnterCs.Action) -> some View {
        environment(\.enterCs, .init(action: action))
    }
}
