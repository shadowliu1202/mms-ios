import SwiftUI

struct LobbyScreen: View {
    struct Destination: Hashable {}
    @State private var isDrawerOpen = false
    @State private var selectedNavigationItem = 0

    var body: some View {
        ZStack {
            TabView(selection: $selectedNavigationItem) {
                HomeView(isDrawerOpen: $isDrawerOpen)
                    .tag(0)
                FavoriteView(isDrawerOpen: $isDrawerOpen)
                    .tag(1)
                ChatView(isDrawerOpen: $isDrawerOpen)
                    .tag(2)
                ProfileView(isDrawerOpen: $isDrawerOpen)
                    .tag(3)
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
                content: AnyView(DrawerView(selectedNavigationItem: $selectedNavigationItem, isDrawerOpen: $isDrawerOpen))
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
    }
}

enum NavigationDrawerRowType: Int, CaseIterable {
    case home = 0
    case favorite
    case chat
    case profile

    var title: String {
        switch self {
        case .home:
            "Home"
        case .favorite:
            "Favorite"
        case .chat:
            "Chat"
        case .profile:
            "Profile"
        }
    }

    var iconName: String {
        switch self {
        case .home:
            "home"
        case .favorite:
            "favorite"
        case .chat:
            "chat"
        case .profile:
            "profile"
        }
    }
}
