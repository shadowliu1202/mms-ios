import SwiftUI

struct HomeView: View {
    
    @Binding var isDrawerOpen: Bool
    @State var path = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $path) {
            VStack {
                // Custom Toolbar with title and hamburger menu
                ToolbarView(title: "Home", iconAction: {
                    // Toggle drawer open/close when the button is tapped
                    isDrawerOpen.toggle()
                })
                Spacer()
                
                // Main content of the HomeView
                Text("Home View")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                
                NavigationLink(value: Home2Route(), label: {
                    Text("Home2Route")
                        .padding(.horizontal, 8)
                        .padding(.vertical, 12)
                        .foregroundStyle(.gray)
                })
                Spacer()
            }
            .registerHome2Destination()
            .padding(.horizontal, 24)
        }
    }
}

struct FavoriteView: View {
    
    @Binding var isDrawerOpen: Bool
    
    var body: some View {
        VStack{
            ToolbarView(title: "Favorite", iconAction: {
                isDrawerOpen.toggle()
            })
            
            Spacer()
            Text("Favorite View")
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

struct ChatView: View {
    
    @Binding var isDrawerOpen: Bool
    
    var body: some View {
        VStack{
            ToolbarView(title: "Chat", iconAction: {
                isDrawerOpen.toggle()
            })
            
            Spacer()
            Text("Chat View")
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

struct ProfileView: View {
    
    @Binding var isDrawerOpen: Bool
    
    var body: some View {
        VStack{
            ToolbarView(title: "Profile", iconAction: {
                isDrawerOpen.toggle()
            })
            
            Spacer()
            Text("Profile View")
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}


struct Home2Route: Hashable {}

extension View {
    func registerHome2Destination() -> some View {
        navigationDestination(for: Home2Route.self) { _ in
            Home2Screen()
        }
    }
}

struct Home2Screen: View {
    
    var body: some View {
        VStack{
            Spacer()
            Text("Home2Screen View")
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}
