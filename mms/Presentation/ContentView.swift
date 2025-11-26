import Factory
import KMPNativeCoroutinesAsync
import SwiftUI

struct ContentView: View {
    @Environment(MmsViewModel.self) var mmsViewModel
    @State private var toastItem: ToastItem?
    @State private var isDrawerOpen = false
    @State var path = NavigationPath()
    @State private var selectedNavigationItem: RootDestination = .home
    @Injected(\.toastManager) var toastManager

    var body: some View {
        MmsNavigationStack(
            isDrawerOpen: $isDrawerOpen,
            selectedNavigationItem: $selectedNavigationItem,
            path: $path
        )
        .environment(\.balance, mmsViewModel.balance)
        .bindCustomerServiceManager()
        .bindOutOfServiceManager()
        .onChange(of: mmsViewModel.isLoggedIn, initial: true) { previoudValue, isLoggedIn in
            if !isLoggedIn { mmsViewModel.logout() }
        }
        .onHandleError { error in
            toastManager.show(
                position: .top(adaptForDynamicIsland: false),
                backgroundColor: .black,
                duration: .long,
                closeOnGesture: true
            ) {
                HStack {
                    Image(.SBK)
                    Text(error.localizedDescription)
                }
                .foregroundStyle(.white)
                .padding(16)
            }
        }
        .onNavigator({ path.append($0) }, { path.removeLast(path.count) }, { path.removeLast($0) })
        .onShowToast { item in
            toastManager.show(
                position: .top(adaptForDynamicIsland: false),
                backgroundColor: .black,
                duration: .long,
                closeOnGesture: true
            ) {
                HStack {
                    Image(.SBK)
                    Text(item.text)
                }
                .foregroundStyle(.white)
                .padding(16)
            }
        }
        .onBackToHome {
            withAnimation {
                selectedNavigationItem = .home
                path.removeLast(path.count)
            }
        }
        .onConfig(config: mmsViewModel.contextConfiguration)
    }
}
