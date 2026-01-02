import SwiftUI

struct MmsNavigationStack: View {
    @Environment(MmsViewModel.self) var vm

    @Binding var isDrawerOpen: Bool
    @Binding var selectedNavigationItem: RootDestination
    @Binding var path: NavigationPath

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
            .registerDestination()
            .forgetPasswordDestination()
            .errorDestination()
            .registerCsDestinations(isDrawerOpen: $isDrawerOpen)
            .depositDestination(isDrawerOpen: $isDrawerOpen)
            .withdrawalDestination(isDrawerOpen: $isDrawerOpen)
            .notificationDestination(isDrawerOpen: $isDrawerOpen)
            .promotionDestination(isDrawerOpen: $isDrawerOpen)
            .profileDestination(isDrawerOpen: $isDrawerOpen)
            .lobbyForgetPasswordDestination()
            .resultDestination()
        }
        .animation(.default, value: vm.isLoggedIn)
        .agreementCover()
        .passwordExpired()
        .attachSideDrawer(
            isDrawerOpen: $isDrawerOpen,
            selectedNavigationItem: $selectedNavigationItem,
            path: $path
        )
        .loginEntry()
        .profileEntry()
    }
}
