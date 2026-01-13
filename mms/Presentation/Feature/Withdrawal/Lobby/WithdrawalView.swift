import shared
import SwiftUI

extension View {
    func withdrawalDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: WithdrawalView.Destination.self) { _ in
            WithdrawalView(isDrawerOpen: isDrawerOpen)
        }
    }
}

struct WithdrawalView: View {
    struct Destination: Hashable {}

    @Environment(MmsViewModel.self) var vm
    @Environment(\.backToHome) var backToHome
    @Environment(\.enterKyc) var enterKyc
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @Binding var isDrawerOpen: Bool
    @State var model = WithdrawalModel()
    @State var authChannel: WithdrawalDto.ChannelThirdParty?
    @State var showAddAccountSheet: Bool = false

    var body: some View {
        WithdrawalContentView(
            isDrawerOpen: $isDrawerOpen,
            showAddAccountSheet: $showAddAccountSheet,
            identity: vm.playerIdentity,
            lobby: model.withdrawalLobby,
            banks: model.banks,
            onNavKyc: { enterKyc($0.isMerchantKycQualified) },
            onNavChannel: {
                if let channel = $0 as? WithdrawalDto.ChannelThirdParty, channel.preTask == .authorization {
                    authChannel = channel
                } else {
                    // TODO: navigator
                }
            },
            onAddAccount: { model.addAccount(account: $0) },
            onNavHistory: {},
            onNavLog: { _ in },
            onBackToHome: { backToHome() }
        )
        .taskOnConnect(id: vm.playerIdentity.description) {
            if let member = await vm.playerIdentity as? PlayerIdentity.Member,
               member.profile.kycStatus == .verified
            {
                await model.initialize()
            }
        }
        .withdrawalAuthSheet(
            item: $authChannel,
            onSuccess: { _ in
                // TODO: navigator
            },
            onFailure: {
                showToast(
                    .init(
                        image: .Segment.sheetFailure,
                        content: "common_reject",
                        type: .error,
                        position: .center
                    )
                )
            }
        )
        .onConsume(model, handleError) { event in
            switch event {
            case .addAccountSuccess:
                showAddAccountSheet = false
                showToast(
                    .init(
                        image: .Segment.add,
                        content: "withdrawal_add_account_success",
                        type: .general,
                        position: .center
                    )
                )

            case .addAccountFailure:
                showAddAccountSheet = false
                showToast(
                    .init(
                        image: .Segment.add,
                        content: "withdrawal_add_account_failure",
                        type: .error,
                        position: .center
                    )
                )

            case .addAccountForbidden:
                showAddAccountSheet = false
                showToast(
                    .init(
                        image: .Segment.add,
                        content: "withdrawal_bank_account_unavailable",
                        type: .error,
                        position: .center
                    )
                )
            }
        }
    }
}

private struct WithdrawalContentView: View {
    private static let MAX_BANK_COUNT = 3

    @Binding var isDrawerOpen: Bool
    @Binding var showAddAccountSheet: Bool

    @State var isEditing: Bool = false
    @State var showMaxBankCountAlert: Bool = false

    let identity: PlayerIdentity?
    let lobby: WithdrawalDto.Lobby?
    let banks: [Bank]?
    let onNavKyc: (MemberProfile) -> Void
    let onNavChannel: (WithdrawalDto.Channel) -> Void
    let onAddAccount: (BankAccount) -> Void
    let onNavHistory: () -> Void
    let onNavLog: (WithdrawalDto.Log) -> Void
    let onBackToHome: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(.Module.withdrawal)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 64, height: 64)
                    .foregroundStyle(.themeColor(for: .primary))

                Spacer().frame(height: 12)

                Text("common_withdrawal")
                    .themeFont(.title)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))

                let member = identity as? PlayerIdentity.Member
                LoadingContainer(member) { member in
                    if member.profile.kycStatus != .verified {
                        Spacer().frame(height: 32)
                        KycStatusView(status: member.profile.kycStatus)
                            .onTapGesture {
                                if [KycStatus.pending, KycStatus.pendingResubmit].contains(member.profile.kycStatus) {
                                    onNavKyc(member.profile)
                                }
                            }
                    } else {
                        LoadingContainer2(lobby, banks) { lobby, banks in
                            VStack {
                                Spacer().frame(height: 24)
                                ruleView(rule: lobby.rules)
                                Spacer().frame(height: 32)
                                channelBlock(by: lobby.channels)
                                Spacer().frame(height: 16)
                                activityBlock()
                                Spacer().frame(height: 16)
                                historyBlock(logs: lobby.logs)
                            }
                            .addAccountSheet(
                                isPresented: $showAddAccountSheet,
                                banks: banks,
                                withdrawalName: member.profile.realName,
                                onSubmit: { onAddAccount($0) }
                            )
                        }
                    }
                }
            }
            .padding(16)
        }
        .menuTopBar(onTapLogo: { onBackToHome() }, isDrawerOpen: $isDrawerOpen)
    }

    @ViewBuilder
    func ruleView(rule: WithdrawalRules) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text("withdrawal_number_per_day")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(.themeColor(for: .textSecondary))
                Text(rule.countLimit.total!.description)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))
            }
            Divider()
            HStack {
                Text("withdrawal_daily_limit")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(.themeColor(for: .textSecondary))
                Text(rule.amountLimit.total!.description)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))
            }

            Divider()
            HStack {
                Text("withdrawal_turnover")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(.themeColor(for: .textSecondary))
                Text(rule.turnoverRequest.formatString())
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))
            }
            Divider()
        }
        .themeFont(.callout)
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    func channelBlock(by channels: [WithdrawalDto.Channel]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(.Module.withdrawal)
                    .renderingMode(.template)
                Text("common_channel")
                    .themeFont(.title3)
                    .bold()

                if !channels.isEmpty {
                    Spacer()
                    Button {
                        withAnimation { isEditing.toggle() }
                    } label: {
                        Group {
                            if isEditing {
                                Text("common_done")
                            } else {
                                Text("common_edit")
                            }
                        }
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                    }
                    .background {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.themeColor(for: .onPrimary), lineWidth: 1)
                    }
                }
            }
            .foregroundStyle(.themeColor(for: .onPrimary))

            if channels.isEmpty {
                Text("withdrawal_no_channel_available")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.themeColor(for: .onPrimary).opacity(0.5), lineWidth: 1)
                    )
                    .foregroundStyle(.themeColor(for: .onPrimary))
            } else {
                ForEach(channels, id: \.uniqueId) { channel in
                    channelView(channel: channel)
                }
            }

            if isEditing {
                Button {
                    if channels.count(where: { $0 is WithdrawalDto.ChannelBankTransfer }) < WithdrawalContentView.MAX_BANK_COUNT {
                        showAddAccountSheet = true
                    } else {
                        showMaxBankCountAlert = true
                    }
                } label: {
                    Text("withdrawal_add_account")
                        .themeFont(.body)
                        .bold()
                        .foregroundStyle(.themeColor(for: .onPrimary))
                        .padding(.vertical, 10)
                        .padding(.horizontal, 12)
                        .frame(maxWidth: .infinity)
                }
                .background {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(.themeColor(for: .onPrimary), lineWidth: 1)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .primaryBlock()
        .onAppear { if channels.isEmpty { isEditing = true } }
        .onChange(of: channels) { if channels.isEmpty { isEditing = true } }
        .alert("common_kindly_remind", isPresented: $showMaxBankCountAlert) {
            Button("common_confirm") {}
        } message: {
            Text("withdrawal_max_bank_account")
        }
    }

    @ViewBuilder
    func channelView(channel: WithdrawalDto.Channel) -> some View {
        switch onEnum(of: channel) {
        case let .bankTransfer(item):
            WithdrawalBankTransferChannelView(isEditing: isEditing, channel: item) {
                if isEditing {
                } else {
                    onNavChannel($0)
                }
            }
        case let .thirdParty(item):
            WithdrawalThirdPartyChannelView(isEditing: isEditing, channel: item) {
                onNavChannel($0)
            }
        }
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
                Text("withdrawal_no_notification")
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
    func historyBlock(logs: [WithdrawalDto.Log]) -> some View {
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
            .onTapGesture { onNavHistory() }

            if logs.isEmpty {
                Text("withdrawal_no_history")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.themeColor(for: .border), lineWidth: 1)
                    )
                    .foregroundStyle(.themeColor(for: .textPrimary))
            } else {
                ForEach(logs, id: \.displayId) { item in
                    WithdrawalLogView(log: item) { onNavLog($0) }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .secondaryBlock()
    }
}

#Preview {
    WithdrawalContentView(
        isDrawerOpen: .constant(false),
        showAddAccountSheet: .constant(false),
        identity: PlayerIdentity.Member(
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
                kycStatus: .verified
            ),
            session: .init(isConfirmTerm: false)
        ),
        lobby: .init(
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
            },
            channels: [
                WithdrawalDto.ChannelThirdParty(
                    displayName: "DisplayName",
                    config: .init(
                        channelId: "1",
                        accountId: "1",
                        suggestedAmounts: [],
                        amountLimit: AmountRange(min: AccountCurrency.zero, max: AccountCurrency.zero),
                        isNeedOtp: true
                    ),
                    preTask: .none
                ),
            ],
            rules: .init(
                amountLimit: WithdrawalRulesLimit(
                    total: FiatFactory.shared.create(supportLocale: Philippines(), amount: "1000000000"),
                    remaining: FiatFactory.shared.create(supportLocale: Philippines(), amount: "1000000000")
                ),
                countLimit: WithdrawalRulesLimit(
                    total: 50,
                    remaining: 50
                ),
                turnoverRequest: FiatFactory.shared.create(supportLocale: Philippines(), amount: "1000000000")
            )
        ),
        banks: [],
        onNavKyc: { _ in },
        onNavChannel: { _ in },
        onAddAccount: { _ in },
        onNavHistory: {},
        onNavLog: { _ in },
        onBackToHome: {}
    )
    .environment(\.theme, .default)
}

#Preview("No Data") {
    WithdrawalContentView(
        isDrawerOpen: .constant(false),
        showAddAccountSheet: .constant(false),
        identity: PlayerIdentity.Member(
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
                kycStatus: .verified
            ),
            session: .init(isConfirmTerm: false)
        ),
        lobby: .init(
            logs: [],
            channels: [],
            rules: .init(
                amountLimit: WithdrawalRulesLimit(total: AccountCurrency.zero, remaining: AccountCurrency.zero),
                countLimit: WithdrawalRulesLimit(total: 0, remaining: 0),
                turnoverRequest: AccountCurrency.zero
            )
        ),
        banks: [],
        onNavKyc: { _ in },
        onNavChannel: { _ in },
        onAddAccount: { _ in },
        onNavHistory: {},
        onNavLog: { _ in },
        onBackToHome: {}
    )
    .environment(\.theme, .default)
}

#Preview("Kyc Required") {
    WithdrawalContentView(
        isDrawerOpen: .constant(false),
        showAddAccountSheet: .constant(false),
        identity: PlayerIdentity.Member(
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
        lobby: .init(
            logs: [],
            channels: [],
            rules: .init(
                amountLimit: WithdrawalRulesLimit(total: AccountCurrency.zero, remaining: AccountCurrency.zero),
                countLimit: WithdrawalRulesLimit(total: 0, remaining: 0),
                turnoverRequest: AccountCurrency.zero
            )
        ),
        banks: [],
        onNavKyc: { _ in },
        onNavChannel: { _ in },
        onAddAccount: { _ in },
        onNavHistory: {},
        onNavLog: { _ in },
        onBackToHome: {}
    )
    .environment(\.theme, .default)
}
