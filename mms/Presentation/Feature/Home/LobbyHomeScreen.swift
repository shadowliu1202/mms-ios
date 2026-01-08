import shared
import SwiftUI

struct LobbyHomeScreen: View {
    @Binding var isDrawerOpen: Bool
    @Environment(\.navigator) var navigator
    @Environment(\.enterKyc) var enterKyc
    @Environment(MmsViewModel.self) var vm
    @State var model = LobbyHomeModel()

    let onChangeRootDestination: (RootDestination) -> Void
    let onNavDeposit: () -> Void
    let onNavPromotion: () -> Void
    let onNavNotification: () -> Void

    var body: some View {
        let member = vm.playerIdentity as? PlayerIdentity.Member
        LobbyHomeContent(
            isDrawerOpen: $isDrawerOpen,
            member: member,
            lobbyShortcuts: model.lobbyShortcuts,
            onNavKyc: { enterKyc(member!.profile.isMerchantKycQualified) },
            onNavSportsbook: { onChangeRootDestination(.sbk) },
            onNavSlot: { onChangeRootDestination(.slot) },
            onNavCasino: { onChangeRootDestination(.casino) },
            onNavDeposit: { onNavDeposit() },
            onNavPromotion: { onNavPromotion() },
            onNavNotification: { onNavNotification() },
            onNavDepositMethod: { method in navigator.append(DepositRequestView.Destination(method: method)) }
        )
        .taskOnConnect(id: vm.playerIdentity.description) {
            if member != nil { await model.initialize() }
        }
    }
}

private struct LobbyHomeContent: View {
    @Binding var isDrawerOpen: Bool
    let member: PlayerIdentity.Member?
    let lobbyShortcuts: LobbyShortcuts?
    let onNavKyc: () -> Void
    let onNavSportsbook: () -> Void
    let onNavSlot: () -> Void
    let onNavCasino: () -> Void
    let onNavDeposit: () -> Void
    let onNavPromotion: () -> Void
    let onNavNotification: () -> Void
    let onNavDepositMethod: (DepositMethod) -> Void

    var body: some View {
        LoadingContainer2(member, lobbyShortcuts) { member, lobbyShortcuts in
            ScrollView {
                VStack(spacing: 16) {
                    if member.profile.kycStatus != .verified {
                        KycStatusView(status: member.profile.kycStatus)
                            .onTapGesture {
                                if [KycStatus.pending, KycStatus.pendingResubmit].contains(member.profile.kycStatus) {
                                    onNavKyc()
                                }
                            }
                    }

                    productView(.Lobby.sportsbook) { onNavSportsbook() }
                    productView(.Lobby.slot) { onNavSlot() }
                    productView(.Lobby.casino) { onNavCasino() }

                    moduleBox(
                        icon: .Module.deposit,
                        title: "common_deposit",
                        action: { onNavDeposit() },
                        topTrailingView: { EmptyView() },
                        content: {
                            if member.profile.kycStatus != .verified {
                                hintText("deposit_kyc_unverified")
                            } else if lobbyShortcuts.depositMethods.isEmpty {
                                hintText("deposit_no_channel_available")
                            } else {
                                ForEach(lobbyShortcuts.depositMethods, id: \.id) { item in
                                    DepositMethodView(method: item) { method in
                                        onNavDepositMethod(method)
                                    }
                                }
                            }
                        }
                    )
                    moduleBox(
                        icon: .Module.promotion,
                        title: "common_promotion",
                        action: { onNavPromotion() },
                        topTrailingView: {
                            HStack(alignment: .center, spacing: 10) {
                                Text("LV2")
                                    .themeFont(.headline)
                                    .bold()
                                    .foregroundStyle(.themeColor(for: .textPrimary))
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color(red: 0.24, green: 0.28, blue: 0.4).opacity(0.1))
                            .cornerRadius(12)
                        },
                        content: { Text("TODO") }
                    )
                    moduleBox(
                        icon: .Module.notification,
                        title: "common_notification",
                        action: { onNavNotification() },
                        topTrailingView: {
                            HStack(alignment: .center, spacing: 10) {
                                Text(String("99+"))
                                    .themeFont(.headline)
                                    .bold()
                                    .foregroundStyle(.themeColor(for: .onButtonPrimary))
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(.themeColor(for: .textPrimary))
                            .cornerRadius(12)
                        },
                        content: { Text("TODO") }
                    )
                }
                .padding(.horizontal, 16)
            }
        }
        .frame(maxHeight: .infinity)
        .menuTopBar(onTapLogo: {}, isDrawerOpen: $isDrawerOpen)
    }

    @ViewBuilder
    private func productView(
        _ image: ImageResource,
        _ action: @escaping () -> Void
    ) -> some View {
        Image(image)
            .resizable()
            .scaledToFit()
            .onTapGesture { action() }
    }

    @ViewBuilder
    private func moduleBox(
        icon: ImageResource,
        title: LocalizedStringKey,
        action: @escaping () -> Void,
        @ViewBuilder topTrailingView: @escaping () -> some View,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        VStack {
            HStack {
                Image(icon)
                Text(title)
                    .themeFont(.title3)
                    .bold()
                Image(.chevronRight)
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .textTertiary))
                Spacer()
                topTrailingView()
            }
            .onTapGesture { action() }
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .secondaryBlock()
    }

    @ViewBuilder
    private func hintText(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .fontWeight(.medium)
            .themeFont(.callout)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.themeColor(for: .border), lineWidth: 1)
            )
    }
}

#Preview {
    LobbyHomeContent(
        isDrawerOpen: .constant(false),
        member: .init(
            profile: .init(
                gameId: "",
                displayId: "",
                realName: "",
                level: 1,
                exp: Percentage(percent: 0),
                autoUseCoupon: true,
                contact: .init(email: nil, mobile: nil),
                isMerchantKycQualified: true,
                isFirstDepositDone: true,
                isPasswordExpired: false,
                kycStatus: .pending
            ),
            session: .init(isConfirmTerm: false)
        ),
        lobbyShortcuts: .init(depositMethods: []),
        onNavKyc: {},
        onNavSportsbook: {},
        onNavSlot: {},
        onNavCasino: {},
        onNavDeposit: {},
        onNavPromotion: {},
        onNavNotification: {},
        onNavDepositMethod: { _ in }
    )
    .environment(\.theme, .default)
}

#Preview {
    LobbyHomeContent(
        isDrawerOpen: .constant(false),
        member: .init(
            profile: .init(
                gameId: "",
                displayId: "",
                realName: "",
                level: 1,
                exp: Percentage(percent: 0),
                autoUseCoupon: true,
                contact: .init(email: nil, mobile: nil),
                isMerchantKycQualified: true,
                isFirstDepositDone: true,
                isPasswordExpired: false,
                kycStatus: .pending
            ),
            session: .init(isConfirmTerm: false)
        ),
        lobbyShortcuts: .init(depositMethods: []),
        onNavKyc: {},
        onNavSportsbook: {},
        onNavSlot: {},
        onNavCasino: {},
        onNavDeposit: {},
        onNavPromotion: {},
        onNavNotification: {},
        onNavDepositMethod: { _ in }
    )
    .environment(\.theme, .default)
}
