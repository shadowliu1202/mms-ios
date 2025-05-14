//
//  LobbyScreen.swift
//  mms
//
//  Created by Neil on 2025/5/14.
//

import SwiftUI

struct LobbyScreen: View {
    @State private var isDrawerOpen = false
    @State private var selectedNavigationItem = 0

    
    var body: some View {
        NavigationStack {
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
                
                NavigationMenu(isShowing: $isDrawerOpen, content: AnyView(DrawerView(selectedNavigationItem: $selectedNavigationItem, isDrawerOpen: $isDrawerOpen)))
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
}

enum NavigationDrawerRowType: Int, CaseIterable {
    case home = 0
    case favorite
    case chat
    case profile
    
    var title: String {
        switch self {
        case .home:
            return "Home"
        case .favorite:
            return "Favorite"
        case .chat:
            return "Chat"
        case .profile:
            return "Profile"
        }
    }
    
    var iconName: String {
        switch self {
        case .home:
            return "home"
        case .favorite:
            return "favorite"
        case .chat:
            return "chat"
        case .profile:
            return "profile"
        }
    }
}
