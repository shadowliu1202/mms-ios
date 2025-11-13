import SwiftUI

struct MmsNavigationStack: View {
    @Binding var isDrawerOpen: Bool
    @Binding var selectedNavigationItem: RootDestination
    @Binding var path: NavigationPath
    @Environment(MmsViewModel.self) var vm
    @Environment(\.showToast) var showToast
    @State private var isLoginShow = false

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                switch selectedNavigationItem {
                case .home:
                    if vm.isLoggedIn {
                        LobbyHomeScreen(
                            isDrawerOpen: $isDrawerOpen,
                            onChangeRootDestination: { destination in
                                withAnimation {
                                    selectedNavigationItem = destination
                                }
                            },
                            onNavDeposit: { path.append(DepositView.Destination()) },
                            onNavPromotion: { path.append(PromotionView.Destination()) },
                            onNavNotification: { path.append(NotificationView.Destination()) }
                        )
                    } else {
                        LandingHomeScreen(
                            isDrawerOpen: $isDrawerOpen,
                            onRootDestinationChange: { destination in
                                withAnimation {
                                    selectedNavigationItem = destination
                                }
                            }
                        )
                    }
                case .sbk: SbkScreen(isDrawerOpen: $isDrawerOpen)
                case .casino:
                    CasinoScreen(isDrawerOpen: $isDrawerOpen)
                case .slot:
                    SlotScreen(isDrawerOpen: $isDrawerOpen)
                case .numbergame:
                    NumberGameScreen(isDrawerOpen: $isDrawerOpen)
                case .arcade:
                    ArcadeScreen(isDrawerOpen: $isDrawerOpen)
                        .registerArcadeGraph()
                case .p2p:
                    P2pScreen(isDrawerOpen: $isDrawerOpen)
                }
            }
            .responsibleGamingDestination()
            .privacyPolicyDestination()
            .termsOfUseDestination()
            .registerDestination(isDrawerOpen: $isDrawerOpen)
            .forgetPasswordDestination(isDrawerOpen: $isDrawerOpen)
            .errorDestination()
            .registerCsDestinations(isDrawerOpen: $isDrawerOpen)
            .depositDestination(isDrawerOpen: $isDrawerOpen)
            .withdrawalDestination(isDrawerOpen: $isDrawerOpen)
            .notificationDestination(isDrawerOpen: $isDrawerOpen)
            .promotionDestination(isDrawerOpen: $isDrawerOpen)
        }
        .animation(.default, value: vm.isLoggedIn)
        .loginSheet(isPresented: $isLoginShow)
        .onHandleError { error in
            showToast(.init(text: "\(error.localizedDescription)", type: .error))
        }
        .onChange(of: vm.isLoggedIn, initial: true) { previoudValue, isLoggedIn in
            print("logged in changed \(isLoggedIn) \(previoudValue)")
            if !isLoggedIn { vm.logout() }
        }
        .onNavigator({ path.append($0) }, { path.removeLast(path.count) }, { path.removeLast() })
        .onConfig(config: vm.contextConfiguration)
        .onStartLogin { isLoginShow = true }
    }
}
