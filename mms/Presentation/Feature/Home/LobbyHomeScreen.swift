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
            onNavDepositMethod: { _ in /* TODO: */ }
        )
        .task(id: vm.playerIdentity) {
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

                    productView(.lobbySportsbook) { onNavSportsbook() }
                    productView(.lobbySlot) { onNavSlot() }
                    productView(.lobbyCasino) { onNavCasino() }

                    moduleBox(
                        icon: .lobbyDeposit,
                        title: "common_deposit",
                        action: { onNavDeposit() },
                        topTrailingView: { EmptyView() },
                        content: {
                            if member.profile.kycStatus != .verified {
                                hintText("Please verify your account to enable deposit channel.")
                            } else if lobbyShortcuts.depositMethods.isEmpty {
                                hintText("There is no deposit channel available currently.")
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
                        icon: .lobbyPromotion,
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
                        icon: .lobbyNotification,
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
        .background(
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 0.96, green: 0.96, blue: 0.96), location: 0.00),
                    Gradient.Stop(color: Color(red: 0.9, green: 0.91, blue: 0.94), location: 1.00),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
        )
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.1), radius: 1.5, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .inset(by: 0.5)
                .stroke(.black.opacity(0.1), lineWidth: 1)
        )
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
