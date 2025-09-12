import SwiftUI

struct LobbyHomeScreen: View {
    @Binding var isDrawerOpen: Bool
    @Environment(\.navigator) var navigator

    var body: some View {
        VStack {
            Spacer()

            Text("HomeView or Default Product or Product")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.green)

            Button {
                navigator.append(LobbyHome2Screen.Destination())
            } label: {
                Text("Home2Route")
                    .padding(.horizontal, 8)
                    .padding(.vertical, 12)
                    .foregroundStyle(.gray)
            }

            Spacer()
        }
        .menuTopBar(title: "home", isDrawerOpen: $isDrawerOpen)
    }
}

extension View {
    func registerHome2Destination() -> some View {
        navigationDestination(for: LobbyHome2Screen.Destination.self) { _ in
            LobbyHome2Screen()
        }
    }
}

struct LobbyHome2Screen: View {
    struct Destination: Hashable {}
    @Environment(\.dismiss) var dismiss
    var body: some View {
        VStack {
            Spacer()
            Text("Home2Screen View")
            Spacer()
        }
        .padding(.horizontal, 24)
        .topBar(
            title: "home2",
            leadingView: { Button { dismiss() } label: { Image(.arrowLeft) } }
        )
    }
}
