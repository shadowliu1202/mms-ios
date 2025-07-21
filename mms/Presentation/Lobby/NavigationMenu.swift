import shared
import SwiftUI

struct NavigationMenu: View {
    @Binding var isShowing: Bool
    var content: AnyView
    var edgeTransition: AnyTransition = .move(edge: .leading)

    var body: some View {
        ZStack(alignment: .bottom) {
            if isShowing {
                content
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
    @Binding var selectedNavigation: RootDestination
    @Binding var isDrawerOpen: Bool
    let onLogout: () -> Void

    @StateObject private var viewModel: NavigationViewModel = .init()
    @Environment(\.navigator) private var navigator

    var body: some View {
        DrawerContent(
            selectedNavigation: $selectedNavigation,
            isDrawerOpen: $isDrawerOpen,
            onNavigate: { navigator.append($0) },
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
    @Binding var selectedNavigation: RootDestination
    @Binding var isDrawerOpen: Bool
    let onNavigate: (any Hashable) -> Void
    let onLogout: () -> Void
    let onBalanceRefreshClicked: () -> Void
    let state: NavigationViewModel.State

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
                GridRow {
                    ProductItem(isSelect: selectedNavigation == .sbk,
                                maintainStatus: state.productStatus(type: .sbk),
                                title: "common_sportsbook", image: "SBK")
                    {
                        selectedNavigation = .sbk
                        isDrawerOpen.toggle()
                    }
                    ProductItem(isSelect: selectedNavigation == .casino,
                                maintainStatus: state.productStatus(type: .casino),
                                title: "common_casino", image: "Casino")
                    {
                        selectedNavigation = .casino
                        isDrawerOpen.toggle()
                    }
                    ProductItem(isSelect: selectedNavigation == .slot,
                                maintainStatus: state.productStatus(type: .slot),
                                title: "common_slot", image: "Slot")
                    {
                        selectedNavigation = .slot
                        isDrawerOpen.toggle()
                    }
                    ProductItem(isSelect: selectedNavigation == .numbergame,
                                maintainStatus: state.productStatus(type: .numberGame),
                                title: "common_keno", image: "Number Game")
                    {
                        selectedNavigation = .numbergame
                        isDrawerOpen.toggle()
                    }
                }
                .frame(maxWidth: .infinity)
                GridRow {
                    ProductItem(isSelect: selectedNavigation == .p2p,
                                maintainStatus: state.productStatus(type: .p2P),
                                title: "common_p2p", image: "P2P")
                    {
                        selectedNavigation = .p2p
                        isDrawerOpen.toggle()
                    }
                    ProductItem(isSelect: selectedNavigation == .arcade,
                                maintainStatus: state.productStatus(type: .arcade),
                                title: "common_arcade", image: "Arcade")
                    {
                        selectedNavigation = .arcade
                        isDrawerOpen.toggle()
                    }
                }
                .frame(maxWidth: .infinity)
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
    }
}

extension DrawerContent {
    @ViewBuilder
    func playerInfo() -> some View {
        HStack {
            Image("Profile")
            Spacer().width(10)
            VStack(alignment: .leading) {
                Text(state.playerInfo?.displayId ?? "")
                Text(state.playerInfo?.gameId ?? "")
            }
            Spacer()
            VStack(spacing: 1) {
                Image("Crown")
                Text("common_level_2 \(String(state.playerInfo?.level ?? 0))")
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
    DrawerContent(selectedNavigation: .constant(.casino),
                  isDrawerOpen: .constant(true),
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
                  ))
                  .environment(\.theme, .default)
                  .preferredColorScheme(.dark)
}

private struct ProductItem: View {
    @State var isSelect: Bool
    let maintainStatus: MaintananceStatus
    let title: LocalizedStringKey
    let image: String
    let onClick: () -> Void

    var body: some View {
        Button {
            onClick()
        } label: {
            Label(title: {
                Text(title)
            }, icon: {
                ZStack(alignment: .center) {
                    Circle()
                        .fill(isSelect ? .primaryDefault.opacity(0.5) : .greyScaleDefault)
                    Image(image)
                        .resizable()
                        .renderingMode(isSelect ? .template : .original)
                        .foregroundColor(.white)
                        .padding(10)
                        .overlay {
                            if case let .until(time) = maintainStatus {
                                Circle()
                                    .fill(.greyScaleDefault.opacity(0.7))
                                    .stroke(Color.gray, style: StrokeStyle(lineWidth: 2, dash: [2, 2]))
                                let remain = time.toDate().timeIntervalSince(Date())
                                Text(formatTimeInterval(remain))
                                    .multilineTextAlignment(.center)
                                    .foregroundColor(.white)
                                    .font(Font.custom("PingFang SC", size: 12).weight(.semibold))
                            }
                        }
                }
                .frame(width: 56, height: 56)
            })
            .labelStyle(VerticalLabelStyle(isSelect: isSelect))
        }
    }
}

struct VerticalLabelStyle: LabelStyle {
    let isSelect: Bool
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.icon
            configuration.title
                .font(Font.custom("PingFang SC", size: 14))
                .multilineTextAlignment(.center)
                .foregroundColor(isSelect ? .greyScaleWhite : .textPrimary)
        }
    }
}

private func formatTimeInterval(_ interval: TimeInterval) -> String {
    let formatter = DateComponentsFormatter()
    formatter.allowedUnits = [.minute, .second]
    formatter.unitsStyle = .positional // Outputs "mm:ss"
    formatter.zeroFormattingBehavior = .pad // Ensures leading zeros (e.g., "05:09")
    return formatter.string(from: interval) ?? "00:00"
}
