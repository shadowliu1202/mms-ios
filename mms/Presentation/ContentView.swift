import Factory
import KMPNativeCoroutinesAsync
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var mmsViewModel: MmsViewModel
    @Environment(\.scenePhase) var scenePhase
    @Environment(\.navigator) var navigator
    @State private var toastItem: ToastItem?

    var body: some View {
        ZStack {
            if mmsViewModel.isLoggedIn && mmsViewModel.isLoginReady {
                LobbyScreen().id("Lobby")
                    .transition(.move(edge: .trailing))
            } else {
                LandingScreen().id("Landing")
                    .transition(.move(edge: .leading))
            }
        }
        .bindCustomerServiceManager()
        .bindOutOfServiceManager()
        .environment(\.isCsProcessing, $mmsViewModel.isCsProcessing)
        .onShowToast { toastItem = $0 }
        .simpleToast(
            item: $toastItem,
            options: .init(
                alignment: .bottom,
                hideAfter: 2,
                modifierType: .slide
            ),
            content: { ToastView(item: $0) }
        )
    }
}
