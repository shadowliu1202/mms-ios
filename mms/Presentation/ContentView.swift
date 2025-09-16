import Factory
import KMPNativeCoroutinesAsync
import SwiftUI

struct ContentView: View {
    @Environment(MmsViewModel.self) var mmsViewModel
    @State private var toastItem: ToastItem?
    @State private var isDrawerOpen = false
    @State var path = NavigationPath()
    @State private var selectedNavigationItem: RootDestination = .home

    var body: some View {
        MmsNavigationStack(
            isDrawerOpen: $isDrawerOpen,
            selectedNavigationItem: $selectedNavigationItem,
            path: $path
        )
        .agreementCover()
        .attachSideDrawer(
            isDrawerOpen: $isDrawerOpen,
            selectedNavigationItem: $selectedNavigationItem,
            path: $path
        )
        .bindCustomerServiceManager()
        .bindOutOfServiceManager()
        .onShowToast { toastItem = $0 }
        .onBackToHome {
            withAnimation {
                selectedNavigationItem = .home
                path.removeLast(path.count)
            }
        }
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
