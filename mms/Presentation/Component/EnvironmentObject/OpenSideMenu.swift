import SwiftUI

struct OpenSideMenu {
    typealias Action = () -> Void
    let action: Action
    func callAsFunction() {
        action()
    }
}

struct OpenSideMenuKey: EnvironmentKey {
    static var defaultValue: OpenSideMenu = OpenSideMenu {  }
}

extension EnvironmentValues {
    var openSideMenu: OpenSideMenu {
        get { self[OpenSideMenuKey.self] }
        set { self[OpenSideMenuKey.self] = newValue }
    }
}

extension View {
    func onOpenSideMenu(_ action: @escaping OpenSideMenu.Action) -> some View {
        environment(\.openSideMenu, .init(action: action))
    }
}
