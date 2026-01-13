import Foundation
import shared
import SwiftUI

struct WithdrawalBankTransferChannelView: View {
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().prepend(Date())

    @State private var countDownSecond: Duration = .zero

    let isEditing: Bool
    let channel: WithdrawalDto.ChannelBankTransfer
    let onTapChannel: (WithdrawalDto.ChannelBankTransfer) -> Void

    var body: some View {
        Button { onTapChannel(channel) } label: {
            HStack {
                Image(icon())
                    .resizable()
                    .frame(width: 32, height: 32)

                VStack(alignment: .leading, spacing: 2) {
                    Text(channel.displayName)
                        .themeFont(.body)
                        .bold()

                    Text(channel.beneficiary.accountNumber)
                        .themeFont(.callout)

                    if countDownSecond > .zero {
                        Text("Currently Restricted. Next Available in: \(countDownSecond.toMinuteSecondString())")
                            .foregroundStyle(.themeColor(for: .statusWarning))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(BankTransferChannelButton(isEditing: isEditing))
        .disabled(!isEnabled())
        .onReceive(timer) { _ in
            let duration = channel.beneficiary.lockedUntil?.toDate().getRemainSeconds() ?? .zero
            if duration <= .zero { countDownSecond = .zero } else { countDownSecond = duration }
        }
        .onAppear { countDownSecond = channel.beneficiary.lockedUntil?.toDate().getRemainSeconds() ?? .zero }
        .onChange(of: channel.beneficiary.lockedUntil) { countDownSecond = channel.beneficiary.lockedUntil?.toDate().getRemainSeconds() ?? .zero }
    }

    func isEnabled() -> Bool {
        channel.beneficiary.lockedUntil == nil
    }

    func icon() -> ImageResource {
        switch channel.beneficiary.bankId {
        case 3002: .OnlineBank.BDO
        case 3003: .OnlineBank.UBP
        case 3004: .OnlineBank.RCBC
        default: .OnlineBank.default
        }
    }
}

private struct BankTransferChannelButton: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled: Bool

    let isEditing: Bool

    func makeBody(configuration: Self.Configuration) -> some View {
        HStack {
            configuration.label

            if isEnabled && isEditing {
                Image(.chevronRight)
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .primary))
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.themeColor(for: .primary), lineWidth: 1)
                    )
            } else if isEnabled && !isEditing {
                Image(.chevronRight)
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .textTertiary))
            }
        }
        .foregroundStyle(.themeColor(for: isEnabled ? .textPrimary : .onPrimary))
        .padding(.horizontal, 12)
        .padding(.vertical, 16)
        .background(isEnabled ? .white : .black.opacity(0.75))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.2), radius: 1.5, x: 0, y: 1)
        .shadow(color: .black.opacity(0.1), radius: 0.5, x: 0, y: 0)
        .shadow(color: .black.opacity(0.25), radius: 0.5, x: 0, y: 0)
        .opacity(configuration.isPressed ? 0.7 : 1.0)
    }
}

#Preview {
    VStack {
        WithdrawalBankTransferChannelView(
            isEditing: true,
            channel: WithdrawalDto.ChannelBankTransfer(
                displayName: "Editing not locked",
                config: .init(
                    channelId: "1",
                    accountId: "1",
                    suggestedAmounts: [],
                    amountLimit: AmountRange(min: AccountCurrency.zero, max: AccountCurrency.zero),
                    isNeedOtp: true
                ),
                beneficiary: .init(
                    id: "1",
                    accountName: "Account Name ",
                    accountNumber: "*************",
                    bankId: 1,
                    bankName: "Bank Name",
                    lockedUntil: nil,
                    status: .verified
                )
            ),
            onTapChannel: { _ in }
        )
        WithdrawalBankTransferChannelView(
            isEditing: true,
            channel: WithdrawalDto.ChannelBankTransfer(
                displayName: "Editing locked",
                config: .init(
                    channelId: "1",
                    accountId: "1",
                    suggestedAmounts: [],
                    amountLimit: AmountRange(min: AccountCurrency.zero, max: AccountCurrency.zero),
                    isNeedOtp: true
                ),
                beneficiary: .init(
                    id: "1",
                    accountName: "Account Name ",
                    accountNumber: "*************",
                    bankId: 1,
                    bankName: "Bank Name",
                    lockedUntil: KInstant.companion.DISTANT_FUTURE,
                    status: .verified
                )
            ),
            onTapChannel: { _ in }
        )
        WithdrawalBankTransferChannelView(
            isEditing: false,
            channel: WithdrawalDto.ChannelBankTransfer(
                displayName: "Not editing not locked",
                config: .init(
                    channelId: "1",
                    accountId: "1",
                    suggestedAmounts: [],
                    amountLimit: AmountRange(min: AccountCurrency.zero, max: AccountCurrency.zero),
                    isNeedOtp: true
                ),
                beneficiary: .init(
                    id: "1",
                    accountName: "Account Name ",
                    accountNumber: "*************",
                    bankId: 1,
                    bankName: "Bank Name",
                    lockedUntil: nil,
                    status: .verified
                )
            ),
            onTapChannel: { _ in }
        )
        WithdrawalBankTransferChannelView(
            isEditing: false,
            channel: WithdrawalDto.ChannelBankTransfer(
                displayName: "Not editing locked",
                config: .init(
                    channelId: "1",
                    accountId: "1",
                    suggestedAmounts: [],
                    amountLimit: AmountRange(min: AccountCurrency.zero, max: AccountCurrency.zero),
                    isNeedOtp: true
                ),
                beneficiary: .init(
                    id: "1",
                    accountName: "Account Name ",
                    accountNumber: "*************",
                    bankId: 1,
                    bankName: "Bank Name",
                    lockedUntil: KInstant.companion.DISTANT_FUTURE,
                    status: .verified
                )
            ),
            onTapChannel: { _ in }
        )
    }
    .environment(\.theme, .default)
}
