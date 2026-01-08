import shared
import SwiftUI

extension View {
    func depositDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: DepositView.Destination.self) { _ in
            DepositView(isDrawerOpen: isDrawerOpen)
        }
        .depositRequestDestination()
        .thirdPartyWebViewDestination()
        .depositLogDetailDestination()
        .depositHistoryDestination(isDrawerOpen: isDrawerOpen)
    }
}

struct DepositView: View {
    struct Destination: Hashable {}

    @Environment(MmsViewModel.self) var vm
    @Environment(NetworkMonitor.self) var networkMonitor
    @Environment(\.navigator) var navigator
    @Binding var isDrawerOpen: Bool

    @State var model = DepositModel()

    var body: some View {
        let member = vm.playerIdentity as? PlayerIdentity.Member
        DepositContent(
            isDrawerOpen: $isDrawerOpen,
            member: member,
            averageTime: model.averageTime,
            depositLobby: model.depositLobby,
            onNavDepositMethod: { method in navigator.append(DepositRequestView.Destination(method: method)) },
            onNavDepositHistory: { navigator.append(DepositHistoryView.Destination()) },
            onNavDepositDetail: { log in navigator.append(DepositLogDetailView.Destination(id: log.displayId)) }
        )
        .taskOnConnect { await model.initialize() }
    }
}

private struct DepositContent: View {
    @Environment(\.backToHome) var backToHome
    @Environment(\.enterKyc) var enterKyc

    @Binding var isDrawerOpen: Bool
    let member: PlayerIdentity.Member?
    let averageTime: Duration?
    let depositLobby: DepositDto.Lobby?
    let onNavDepositMethod: (DepositMethod) -> Void
    let onNavDepositHistory: () -> Void
    let onNavDepositDetail: (DepositDto.Log) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(.Module.deposit)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 64, height: 64)
                    .foregroundStyle(.themeColor(for: .primary))

                Spacer().frame(height: 12)

                Text("common_deposit")
                    .themeFont(.title)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))

                Spacer().frame(height: 8)
                LoadingContainer(averageTime) { averageTime in
                    Text("deposit_average_time \(averageTime.toMinuteSecondString())")
                }

                Spacer().frame(height: 32)
                LoadingContainer2(member, depositLobby) { member, depositLobby in
                    if member.profile.kycStatus != .verified {
                        KycStatusView(status: member.profile.kycStatus)
                            .onTapGesture {
                                if [KycStatus.pending, KycStatus.pendingResubmit].contains(member.profile.kycStatus) {
                                    enterKyc(member.profile.isMerchantKycQualified)
                                }
                            }
                    } else {
                        VStack(spacing: 16) {
                            depositBlock(methods: depositLobby.methods)
                            promotionBlock()
                            activityBlock()
                            historyBlock(logs: depositLobby.logs)
                        }
                    }
                }
            }
            .padding(16)
        }
        .menuTopBar(onTapLogo: { backToHome() }, isDrawerOpen: $isDrawerOpen)
    }

    @ViewBuilder
    func depositBlock(methods: [DepositMethod]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(.Module.deposit)
                    .renderingMode(.template)
                Text("common_deposit")
                    .themeFont(.title3)
                    .bold()
            }
            .foregroundStyle(.themeColor(for: .onPrimary))

            if methods.isEmpty {
                Text("deposit_no_channel_available")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.themeColor(for: .onPrimary).opacity(0.5), lineWidth: 1)
                    )
                    .foregroundStyle(.themeColor(for: .onPrimary))
            } else {
                ForEach(methods, id: \.id) { item in
                    DepositMethodView(method: item) { method in
                        onNavDepositMethod(method)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .primaryBlock()
    }

    @ViewBuilder
    func promotionBlock() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(.Module.deposit)
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .primary))
                Text("common_promotion")
                    .themeFont(.title3)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))
                Image(.chevronRight)
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .textTertiary))
            }
            .onTapGesture {
                // TODO:
            }

            if true {
                Text("deposit_no_promotion")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.themeColor(for: .border), lineWidth: 1)
                    )
                    .foregroundStyle(.themeColor(for: .textPrimary))
            } else {
                Text("TODO")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .secondaryBlock()
    }

    @ViewBuilder
    func activityBlock() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(.Module.deposit)
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .primary))
                Text("common_activity")
                    .themeFont(.title3)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))
                Image(.chevronRight)
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .textTertiary))
            }
            .onTapGesture {
                // TODO:
            }

            if true {
                Text("deposit_no_activity")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.themeColor(for: .border), lineWidth: 1)
                    )
                    .foregroundStyle(.themeColor(for: .textPrimary))
            } else {
                Text("TODO")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .secondaryBlock()
    }

    @ViewBuilder
    func historyBlock(logs: [DepositDto.Log]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(.Module.deposit)
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .primary))
                Text("common_history")
                    .themeFont(.title3)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))

                Image(.chevronRight)
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .textTertiary))
                Spacer()
            }
            .onTapGesture {
                onNavDepositHistory()
            }

            if logs.isEmpty {
                Text("deposit_no_history")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.themeColor(for: .border), lineWidth: 1)
                    )
                    .foregroundStyle(.themeColor(for: .textPrimary))
            } else {
                ForEach(logs, id: \.displayId) { item in
                    DepositLogView(log: item) { log in
                        onNavDepositDetail(log)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .secondaryBlock()
    }
}

#Preview {
    DepositContent(
        isDrawerOpen: .constant(false),
        member: .init(
            profile: .init(
                gameId: "",
                displayId: "",
                realName: "",
                level: 0,
                exp: .init(percent: 0),
                autoUseCoupon: true,
                contact: .init(email: nil, mobile: nil),
                isMerchantKycQualified: true,
                isFirstDepositDone: true,
                isPasswordExpired: false,
                kycStatus: .verified
            ),
            session: .init(isConfirmTerm: true)
        ),
        averageTime: .zero,
        depositLobby: .init(
            methods: (0 ... 3).map { index in
                .init(
                    id: "\(index)",
                    name: "Method \(index)",
                    amountLimit: .init(min: AccountCurrency.zero, max: AccountCurrency.zero),
                    firstDepositMinAmount: .zero,
                    suggestedAmount: [],
                    sort: index
                )
            },
            logs: (0 ... 4).map { index in
                let status: PaymentStatus = switch index {
                case 0: .processing
                case 1: .documentRequired
                case 2: .succeeded
                default: .failed
                }
                return .init(
                    displayId: "\(index)",
                    status: status,
                    amount: AccountCurrency.zero,
                    createDate: .companion.DISTANT_PAST
                )
            }
        ),
        onNavDepositMethod: { _ in },
        onNavDepositHistory: {},
        onNavDepositDetail: { _ in }
    )
    .environment(\.theme, .default)
}

#Preview("Empty") {
    DepositContent(
        isDrawerOpen: .constant(false),
        member: .init(
            profile: .init(
                gameId: "",
                displayId: "",
                realName: "",
                level: 0,
                exp: .init(percent: 0),
                autoUseCoupon: true,
                contact: .init(email: nil, mobile: nil),
                isMerchantKycQualified: true,
                isFirstDepositDone: true,
                isPasswordExpired: false,
                kycStatus: .verified
            ),
            session: .init(isConfirmTerm: true)
        ),
        averageTime: .zero,
        depositLobby: .init(
            methods: [],
            logs: []
        ),
        onNavDepositMethod: { _ in },
        onNavDepositHistory: {},
        onNavDepositDetail: { _ in }
    )
    .environment(\.theme, .default)
}

#Preview("Kyc unverified") {
    DepositContent(
        isDrawerOpen: .constant(false),
        member: .init(
            profile: .init(
                gameId: "",
                displayId: "",
                realName: "",
                level: 0,
                exp: .init(percent: 0),
                autoUseCoupon: true,
                contact: .init(email: nil, mobile: nil),
                isMerchantKycQualified: true,
                isFirstDepositDone: true,
                isPasswordExpired: false,
                kycStatus: .pending
            ),
            session: .init(isConfirmTerm: true)
        ),
        averageTime: .zero,
        depositLobby: .init(methods: [], logs: []),
        onNavDepositMethod: { _ in },
        onNavDepositHistory: {},
        onNavDepositDetail: { _ in }
    )
    .environment(\.theme, .default)
}

#Preview("Loading") {
    DepositContent(
        isDrawerOpen: .constant(false),
        member: nil,
        averageTime: nil,
        depositLobby: nil,
        onNavDepositMethod: { _ in },
        onNavDepositHistory: {},
        onNavDepositDetail: { _ in }
    )
    .environment(\.theme, .default)
}
