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

    var body: some View {
        DrawerContent(selectedNavigation: $selectedNavigation,
                      isDrawerOpen: $isDrawerOpen,
                      onLogout: onLogout,
                      onBalanceRefreshClicked: viewModel.refreshMenu,
                      state: viewModel.state)
            .onChange(of: isDrawerOpen) { _, newValue in
                if newValue { viewModel.refreshMenu() }
            }
    }
}

struct DrawerContent: View {
    @Binding var selectedNavigation: RootDestination
    @Binding var isDrawerOpen: Bool
    let onLogout: () -> Void
    let onBalanceRefreshClicked: () -> Void
    let state: NavigationViewModel.State

    @State private var isBalanceHidden: Bool = false

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Image("NavigationIcon")
                Spacer()
                Image("Promotion")
                Spacer().width(15)
                Image("Notification-None")
                Spacer().width(15)
                Image("Close")
            }
            .padding(.horizontal, 30)

            Spacer().hieght(29)

            playerInfo().padding(.horizontal, 30)

            Divider().frame(height: 2).background(.greyScaleChatWindow)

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

                Text(isBalanceHidden ? "common_show" : "common_hide")
            }
            .padding(.horizontal, 30)

            Divider().frame(height: 2).background(.greyScaleChatWindow)

            Grid(verticalSpacing: 12) {
                GridRow {
                    ProductItem(isSelect: selectedNavigation == .sbk, title: "common_sportsbook", image: "SBK") {
                        selectedNavigation = .sbk
                        isDrawerOpen.toggle()
                    }
                    ProductItem(isSelect: selectedNavigation == .casino, title: "common_casino", image: "Casino") {
                        selectedNavigation = .casino
                        isDrawerOpen.toggle()
                    }
                    ProductItem(isSelect: selectedNavigation == .slot, title: "common_slot", image: "Slot") {
                        selectedNavigation = .slot
                        isDrawerOpen.toggle()
                    }
                    ProductItem(isSelect: selectedNavigation == .numbergame, title: "common_keno", image: "Number Game") {
                        selectedNavigation = .numbergame
                        isDrawerOpen.toggle()
                    }
                }
                .frame(maxWidth: .infinity)
                GridRow {
                    ProductItem(isSelect: selectedNavigation == .p2p, title: "common_p2p", image: "P2P") {
                        selectedNavigation = .p2p
                        isDrawerOpen.toggle()
                    }
                    ProductItem(isSelect: selectedNavigation == .arcade, title: "common_arcade", image: "Arcade") {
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

                Label("common_customerservice", image: "Customer Service").padding(.horizontal, 30)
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
}

#Preview {
    DrawerContent(selectedNavigation: .constant(.casino),
                  isDrawerOpen: .constant(true),
                  onLogout: {},
                  onBalanceRefreshClicked: {},
                  state: .init(playerBalance: FiatFactory.shared.create(supportLocale: Vietnam.shared, amount: "999999999")))
        .environment(\.theme, .default)
        .preferredColorScheme(.dark)
}

private struct ProductItem: View {
    @State var isSelect: Bool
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
