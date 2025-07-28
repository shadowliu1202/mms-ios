import shared
import SwiftUI

struct NavigationMenu: View {
    @Binding var isShowing: Bool
    var rootDestination: RootDestination
    let onRootChange: (RootDestination) -> Void
    let onNavigate: (any Hashable) -> Void
    let onLogout: () -> Void

    var edgeTransition: AnyTransition = .move(edge: .leading)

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
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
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
            onLogout: onLogout,
            onBalanceRefreshClicked: viewModel.refreshMenu,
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
    let onLogout: () -> Void
    let onBalanceRefreshClicked: () -> Void
    let state: NavigationViewModel.State

    @AppStorage("displayId") var displayId = ""
    @AppStorage("gameId") var gameId = ""
    @AppStorage("gameLevel") var gameLevel = ""

    @State private var isBalanceHidden: Bool = true

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Image("NavigationIcon")
                Spacer()
                Image("Promotion")
                Spacer().width(15)
                Image("Notification-None")
                Spacer().width(15)
                Button {
                    isDrawerOpen.toggle()
                } label: {
                    Image("Close")
                }
            }
            .padding(.horizontal, 30)

            Spacer().height(29)

            playerInfo().padding(.horizontal, 30)

            Divider().frame(height: 2).background(.greyScaleChatWindow)

            playerBalance().padding(.horizontal, 30)

            Divider().frame(height: 2).background(.greyScaleChatWindow)

            Grid(verticalSpacing: 12) {
                let destinations: [RootDestination] = [.sbk, .casino, .slot, .numbergame, .p2p, .arcade]
                let itemsPerRow = 4
                let grouped = destinations.chunked(into: itemsPerRow)

                ForEach(grouped, id: \.self) { row in
                    GridRow {
                        ForEach(row, id: \.self) { destination in
                            ProductItem(
                                isSelect: rootDestination == destination,
                                maintainStatus: state.productStatus(type: destination.toProductType()),
                                title: destination.localizedTitle,
                                image: destination.imageResource
                            ) {
                                onRootChange(destination)
                                isDrawerOpen.toggle()
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 12)

            Divider().frame(height: 2).background(.greyScaleChatWindow)

            VStack(alignment: .leading, spacing: 20) {
                Label("common_deposit", image: "Deposit").padding(.horizontal, 30)

                Label("common_withdrawal", image: "Withdrawl").padding(.horizontal, 30)

                Label("common_customerservice", image: .menuCustomerService)
                    .padding(.horizontal, 30)
                    .onTapGesture {
                        onNavigate(CsMainScreen.Destination())
                        isDrawerOpen.toggle()
                    }
                Button {
                    onLogout()
                } label: {
                    Label("common_logout", image: "Logout").padding(.horizontal, 30)
                }
            }
            .padding(.top, 12)
        }
        .padding(.top, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(.greyScaleSidebar)
        .gesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.width < -50 {
                        withAnimation {
                            isDrawerOpen = false
                        }
                    }
                }
        )
        .onChange(of: state.playerInfo) { _, info in
            displayId = info?.displayId ?? ""
            gameId = info?.gameId ?? ""
            gameLevel = String(info?.level ?? 0)
        }
    }
}

private extension RootDestination {
    func toProductType() -> ProductType {
        switch self {
        case .home: fatalError()
        case .sbk:.sbk
        case .casino:.casino
        case .slot:.slot
        case .numbergame:.numberGame
        case .arcade:.arcade
        case .p2p:.p2P
        }
    }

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

extension DrawerContent {
    @ViewBuilder
    func playerInfo() -> some View {
        HStack {
            Image("Profile")
            Spacer().width(10)
            VStack(alignment: .leading) {
                Text(displayId)
                Text(gameId)
            }
            Spacer()
            VStack(spacing: 1) {
                Image("Crown")
                Text("common_level_2 \(gameLevel)")
                    .font(.custom("PingFang SC", size: 16))
                    .foregroundColor(.complementaryDefault)
            }
        }
    }

    @ViewBuilder
    func playerBalance() -> some View {
        HStack(alignment: .center) {
            Image("Note").padding(.vertical, 12)
            Spacer().width(10)
            if isBalanceHidden {
                Text("\(state.playerBalance.symbol) •••••••")
            } else {
                Text("\(state.playerBalance.symbol) \(state.playerBalance.formatString())")
            }

            Spacer()
            Button {
                onBalanceRefreshClicked()
            } label: {
                Image("Refresh")
            }

            Spacer().width(28)

            Button {
                isBalanceHidden.toggle()
            } label: {
                Text(isBalanceHidden ? "common_show" : "common_hide")
                    .frame(maxWidth: 40)
            }
        }
    }
}

#Preview {
    DrawerContent(
        isDrawerOpen: .constant(true),
        rootDestination: .casino,
        onRootChange: { _ in },
        onNavigate: { _ in },
        onLogout: {},
        onBalanceRefreshClicked: {},
        state: .init(
            playerBalance: FiatFactory.shared.create(supportLocale: Vietnam.shared, amount: "999999999"),
            portalStatus: Portal.MaintenanceProduct(maintenanceUntil: [
                .sbk: Date().addingTimeInterval(10).toInstant(),
                .slot: Date().addingTimeInterval(1000).toInstant(),
            ],
            availableProducts: [])
        )
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
