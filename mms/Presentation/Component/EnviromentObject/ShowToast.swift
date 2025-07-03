import SwiftUI

struct ShowToast {
    typealias Action = (ToastItem) -> Void
    let action: Action
    func callAsFunction(_ toastItem: ToastItem) {
        action(toastItem)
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
