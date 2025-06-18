import Factory
import KMPNativeCoroutinesAsync
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var mmsViewModel: MmsViewModel
    @State private var toastItem: ToastItem?
    @State private var showCs: Bool = false

    var body: some View {
        NavigationStack(path: $mmsViewModel.path) {
            ZStack {
                if mmsViewModel.isLoggedIn {
                    LobbyScreen().id("Lobby")
                        .transition(.move(edge: .trailing))
                } else {
                    LandingScreen().id("Landing")
                        .transition(.move(edge: .leading))
                }
            }
            .errorDestination()
            .termsDestination()
        }
        .fullScreenCover(isPresented: $showCs, content: { Text("test") })
        .customerServiceFloatingButton(true, 3) { showCs = true }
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
        .onNavigator(
            { mmsViewModel.path.append($0) },
            { mmsViewModel.path.removeLast(mmsViewModel.path.count) }
        )
    }
}

#Preview {
    ContentView()
}
