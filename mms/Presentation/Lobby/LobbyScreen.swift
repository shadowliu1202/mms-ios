import SwiftUI

struct LobbyScreen: View {
    struct Destination: Hashable {}
    @State private var isDrawerOpen = false

    var body: some View {
        LobbyDrawer(
            isDrawerOpen: $isDrawerOpen,
            content: { view in
                view.registerCsDestinations(isDrawerOpen: $isDrawerOpen)
            }
        )
    }
}

struct LobbyDrawer<Content: View>: View {
    @State var path = NavigationPath()
    @Binding var isDrawerOpen: Bool
    @State private var selectedNavigationItem: RootDestination = .home
    @Environment(MmsViewModel.self) var vm
    @Environment(\.showToast) var showToast

    let content: (AnyView) -> Content
    var body: some View {
        NavigationStack(path: $path) {
            content(
                AnyView(
                    Group {
                        switch selectedNavigationItem {
                        case .home:
                            HomeScreen(isDrawerOpen: $isDrawerOpen)
                                .registerHome2Destination()
                        case .sbk: SbkScreen(isDrawerOpen: $isDrawerOpen)
                        case .casino:
                            CasinoScreen(isDrawerOpen: $isDrawerOpen)
                        case .slot:
                            SlotScreen(isDrawerOpen: $isDrawerOpen)
                        case .numbergame:
                            NumberGameScreen(isDrawerOpen: $isDrawerOpen)
                        case .arcade:
                            ArcadeScreen(isDrawerOpen: $isDrawerOpen)
                                .registerArcadeGraph()
                        case .p2p:
                            P2pScreen(isDrawerOpen: $isDrawerOpen)
                        }
                    }
                )
            )
        }
        .overlay {
            ZStack {
                if isDrawerOpen {
                    Color.black.opacity(0.5)
                        .edgesIgnoringSafeArea(.all)
                        .onTapGesture {
                            withAnimation {
                                isDrawerOpen = false
                            }
                        }
                }

                NavigationMenu(
                    isShowing: $isDrawerOpen,
                    rootDestination: selectedNavigationItem,
                    onRootChange: { rootDestination in
                        selectedNavigationItem = rootDestination
                        var transaction = Transaction(animation: .none)
                        transaction.disablesAnimations = true
                        withTransaction(transaction) {
                            path.removeLast(path.count)
                        }
                    },
                    onNavigate: { dest in
                        var transaction = Transaction(animation: .none)
                        transaction.disablesAnimations = true
                        withTransaction(transaction) {
                            path.removeLast(path.count)
                            path.append(dest)
                        }
                    },
                    onLogout: {
                        vm.logout()
                    }
                )
            }
        }
        .onHandleError { error in
            showToast(.init(
                text: "\(error.localizedDescription)",
                type: .error
            ))
        }
        .onChange(of: vm.isLoggedIn, initial: true) { previoudValue, isLoggedIn in
            print("logged in changed \(isLoggedIn) \(previoudValue)")
            if !isLoggedIn { vm.logout() }
        }
        .onNavigator({ path.append($0) }, { path.removeLast(path.count) }, { path.removeLast() })
        .onConfig(config: vm.contextConfiguration)
    }
}
