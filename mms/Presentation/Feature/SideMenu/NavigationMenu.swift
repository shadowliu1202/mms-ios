import shared
import SwiftUI

struct NavigationMenu: View {
    @Binding var isShowing: Bool
    var rootDestination: RootDestination
    let onRootChange: (RootDestination) -> Void
    let onNavigate: (any Hashable) -> Void
    let onLogout: () -> Void

    var edgeTransition: AnyTransition = .move(edge: .trailing)

    var body: some View {
        ZStack(alignment: .bottom) {
            if isShowing {
                DrawerView(
                    isDrawerOpen: $isShowing,
                    rootDestination: rootDestination,
                    onRootChange: onRootChange,
                    onNavigate: onNavigate,
                    onLogout: onLogout
                )
                .transition(edgeTransition)
            }
        }

        .frame(maxWidth: 256, maxHeight: .infinity, alignment: .bottom)
        .animation(.easeInOut(duration: 0.2), value: isShowing)
    }
}

enum RootDestination: Int, CaseIterable {
    case home = 0
    case sbk
    case casino
    case slot
    case numbergame
    case arcade
    case p2p
}

struct DrawerView: View {
    @Environment(\.enterProfile) var enterProfile
    @Binding var isDrawerOpen: Bool
    var rootDestination: RootDestination
    let onRootChange: (RootDestination) -> Void
    let onNavigate: (any Hashable) -> Void
    let onLogout: () -> Void

    @State private var viewModel: NavigationViewModel = .init()

    var body: some View {
        DrawerContent(
            isDrawerOpen: $isDrawerOpen,
            rootDestination: rootDestination,
            onRootChange: onRootChange,
            onNavigate: onNavigate,
            onEnterProfile: { enterProfile(.init(animation: false)) },
            onLogout: onLogout,
            state: viewModel.state
        )
        .onChange(of: isDrawerOpen) { _, newValue in
            if newValue { viewModel.refreshMenu() }
        }
    }
}

struct DrawerContent: View {
    @Binding var isDrawerOpen: Bool
    var rootDestination: RootDestination
    let onRootChange: (RootDestination) -> Void
    let onNavigate: (any Hashable) -> Void
    let onEnterProfile: () -> Void
    let onLogout: () -> Void
    let state: NavigationViewModel.State

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(spacing: 0) {
                    let destinations: [RootDestination] = [.sbk, .slot, .casino]

                    ForEach(destinations, id: \.self) { item in
                        menuItem(
                            icon: item.imageResource,
                            text: item.localizedTitle,
                            onTap: { onRootChange(item) }
                        )
                    }

                    if state.playerInfo != nil {
                        Divider()
                            .frame(height: 1)
                            .padding(.vertical, 8)
                            .padding(.leading, 16)

                        menuItem(
                            icon: .Module.deposit,
                            text: "common_deposit",
                            onTap: {
                                onNavigate(DepositView.Destination())
                                isDrawerOpen.toggle()
                            }
                        )

                        menuItem(
                            icon: .Module.withdrawal,
                            text: "common_withdrawal",
                            onTap: {
                                onNavigate(WithdrawalView.Destination())
                                isDrawerOpen.toggle()
                            }
                        )

                        menuItem(
                            icon: .chatClose,
                            text: "Transaction",
                            onTap: {}
                        )

                        menuItem(
                            icon: .chatClose,
                            text: "common_promotion",
                            onTap: {
                                onNavigate(PromotionView.Destination())
                                isDrawerOpen.toggle()
                            }
                        )

                        menuItem(
                            icon: .chatClose,
                            text: "common_notification",
                            onTap: {
                                onNavigate(NotificationView.Destination())
                                isDrawerOpen.toggle()
                            }
                        )

                        menuItem(
                            icon: .chatClose,
                            text: "Service Center",
                            onTap: {
                                onNavigate(CsMainScreen.Destination())
                                isDrawerOpen.toggle()
                            }
                        )

                        menuItem(
                            icon: .Module.accountInfo,
                            text: "accinfo_account",
                            onTap: {
                                onEnterProfile()
                                isDrawerOpen.toggle()
                            }
                        )

                        Divider()
                            .frame(height: 1)
                            .padding(.vertical, 8)
                            .padding(.leading, 16)

                        menuItem(
                            icon: .chatClose,
                            text: "Logout",
                            onTap: {
                                onLogout()
                                isDrawerOpen.toggle()
                            }
                        )
                    }
                }
            }
            NavigationButton.close { isDrawerOpen = false }
                .padding(.vertical, 16)
                .padding(.horizontal, 12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(.themeColor(for: .background))
        .gesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.width > 50 {
                        withAnimation {
                            isDrawerOpen = false
                        }
                    }
                }
        )
    }

    @ViewBuilder
    func menuItem(
        icon: ImageResource,
        text: LocalizedStringKey,
        onTap: (() -> Void)? = nil,
        trailingView: () -> some View = { EmptyView() },
    ) -> some View {
        Button {
            onTap?()
        } label: {
            Image(icon)
                .resizable()
                .renderingMode(.template)
                .foregroundStyle(.themeColor(for: .primary))
                .frame(width: 22, height: 22)
            Text(text)
                .themeFont(.headline)
                .bold()
                .foregroundStyle(.themeColor(for: .textPrimary))
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

private extension RootDestination {
    var localizedTitle: LocalizedStringKey {
        switch self {
        case .home: fatalError()
        case .sbk: "common_sportsbook"
        case .casino: "common_casino"
        case .slot: "common_slot"
        case .numbergame: "common_keno"
        case .p2p: "common_p2p"
        case .arcade: "common_arcade"
        }
    }

    var imageResource: ImageResource {
        switch self {
        case .home: fatalError()
        case .sbk: .SBK
        case .casino: .casino
        case .slot: .slot
        case .numbergame: .numberGame
        case .p2p: .P_2_P
        case .arcade: .arcade
        }
    }
}

#Preview {
    DrawerContent(
        isDrawerOpen: .constant(true),
        rootDestination: .casino,
        onRootChange: { _ in },
        onNavigate: { _ in },
        onEnterProfile: {},
        onLogout: {},
        state: .init(
            playerInfo: MemberProfile(
                gameId: "",
                displayId: "",
                realName: "",
                level: 1,
                exp: Percentage(percent: 0),
                autoUseCoupon: true,
                contact: .init(email: "", mobile: ""),
                isMerchantKycQualified: true,
                isFirstDepositDone: true,
                isPasswordExpired: false,
                kycStatus: .pending
            ),
            portalStatus: Portal.MaintenanceProduct(maintenanceUntil: [
                .sbk: Date().addingTimeInterval(10).toInstant(),
                .slot: Date().addingTimeInterval(1000).toInstant(),
            ],
            availableProducts: [])
        )
    )
    .environment(\.theme, .default)
}
