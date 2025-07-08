import SwiftUI

struct CloseCs {
    typealias Action = () -> Void
    let action: Action
    func callAsFunction() {
        action()
    }
}

struct CloseCsKey: EnvironmentKey {
    static var defaultValue: CloseCs = .init {}
}

extension EnvironmentValues {
    var closeCs: CloseCs {
        get { self[CloseCsKey.self] }
        set { self[CloseCsKey.self] = newValue }
    }
}

extension View {
    func onCloseCs(_ action: @escaping CloseCs.Action) -> some View {
        environment(\.closeCs, .init(action: action))
    }
}
