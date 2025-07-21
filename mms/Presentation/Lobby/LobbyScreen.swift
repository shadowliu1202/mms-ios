import SwiftUI

struct LobbyScreen: View {
    struct Destination: Hashable {}
    @State var path = NavigationPath()
    var body: some View {
        NavigationStack(path: $path) {
            LobbyDrawer()
                .registerCsDestinations()
        }
        .onNavigator(
            { path.append($0) },
            { path.removeLast(path.count) }
        )
    }
}

struct LobbyDrawer: View {
    @State private var isDrawerOpen = false
    @State private var selectedNavigationItem: RootDestination = .home
    @EnvironmentObject var vm: MmsViewModel
    @Environment(\.navigator) var navigator
    @Environment(\.showToast) var showToast
    var body: some View {
        ZStack {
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
                content: AnyView(
                    DrawerView(
                        selectedNavigation: $selectedNavigationItem,
                        isDrawerOpen: $isDrawerOpen,
                        onLogout: { vm.logout() }
                    )
                )
            )
        }
        .gesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.width > 50 {
                        withAnimation {
                            isDrawerOpen = true
                        }
                    } else if value.translation.width < -50 {
                        withAnimation {
                            isDrawerOpen = false
                        }
                    }
                }
        )
        .onOpenSideMenu { isDrawerOpen = true }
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
    }
}
