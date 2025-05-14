import Factory
import KMPNativeCoroutinesAsync
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: MmsViewModel
    @Environment(\.scenePhase) var scenePhase
    @State var path = NavigationPath()
    @State private var isReady: Bool = false
    @StateObject private var testModel = TestModel()
    var body: some View {
        ZStack {
            if vm.isLoggedIn {
                LobbyScreen().id("Lobby")
            } else {
                LandingScreen().id("Landing")
            }
        }
    }
}

#Preview {
    ContentView()
}

class TestModel: ObservableObject {
    @Injected(\.portalAppService) private var portalService

    func test() {
        Task {
            let result = try await asyncFunction(for: portalService.getPortalStatus())
            print("result: \(result)")
        }
    }
}
