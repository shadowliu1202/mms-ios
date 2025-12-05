import SwiftUI

struct ShowToast {
    typealias Action = (ToastConfig) -> Void
    let action: Action
    func callAsFunction(_ toastConfig: ToastConfig) {
        action(toastConfig)
    }
}

struct ShowToastKey: EnvironmentKey {
    static var defaultValue: ShowToast = ShowToast { _ in }
}

extension EnvironmentValues {
    var showToast: ShowToast {
        get { self[ShowToastKey.self] }
        set { self[ShowToastKey.self] = newValue }
    }
}

extension View {
    func onShowToast(_ action: @escaping ShowToast.Action) -> some View {
        environment(\.showToast, ShowToast(action: action))
    }
}
