import Factory
import KMPNativeCoroutinesAsync
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: MmsViewModel
    @Environment(\.scenePhase) var scenePhase
    @State private var isReady: Bool = false

    var body: some View {
        ZStack {
            if vm.isLoggedIn {
                LobbyScreen().id("Lobby")
            } else {
                LandingScreen().id("Landing")
            }
        }
        .errorDestination()
        .termsDestination()
    }
}

#Preview {
    ContentView()
}
