import Foundation
import shared
import SwiftUI

struct WithdrawalThirdPartyChannelView: View {
    let isEditing: Bool
    let channel: WithdrawalDto.ChannelThirdParty
    let onTapChannel: (WithdrawalDto.ChannelThirdParty) -> Void

    var body: some View {
        Button { onTapChannel(channel) } label: {
            HStack {
                Image(icon())
                    .resizable()
                    .frame(width: 32, height: 32)

                Text(channel.displayName)
                    .themeFont(.body)
                    .bold()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(ThirdPartyChannelButton())
        .disabled(isEditing)
    }

    func icon() -> ImageResource {
        switch channel.config.channelId {
        case "00000000-0000-0000-0000-000000000001": .OnlineBank.gCash
        case "00000000-0000-0000-0000-000000000003": .OnlineBank.maya
        default: .OnlineBank.default
        }
    }
}

private struct ThirdPartyChannelButton: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled: Bool

    func makeBody(configuration: Self.Configuration) -> some View {
        HStack {
            configuration.label

            if isEnabled {
                Image(.chevronRight)
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .textTertiary))
            }
        }
        .foregroundStyle(.themeColor(for: .textPrimary))
        .padding(.horizontal, 12)
        .padding(.vertical, 16)
        .background(.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.2), radius: 1.5, x: 0, y: 1)
        .shadow(color: .black.opacity(0.1), radius: 0.5, x: 0, y: 0)
        .shadow(color: .black.opacity(0.25), radius: 0.5, x: 0, y: 0)
        .opacity(configuration.isPressed ? 0.7 : 1.0)
    }
}

#Preview {
    VStack {
        WithdrawalThirdPartyChannelView(
            isEditing: true,
            channel: WithdrawalDto.ChannelThirdParty(
                displayName: "DisplayName",
                config: .init(
                    channelId: "00000000-0000-0000-0000-000000000001",
                    accountId: "1",
                    suggestedAmounts: [],
                    amountLimit: AmountRange(min: AccountCurrency.zero, max: AccountCurrency.zero),
                    isNeedOtp: true
                ),
                preTask: .none
            ),
            onTapChannel: { _ in }
        )
        WithdrawalThirdPartyChannelView(
            isEditing: false,
            channel: WithdrawalDto.ChannelThirdParty(
                displayName: "DisplayName",
                config: .init(
                    channelId: "00000000-0000-0000-0000-000000000001",
                    accountId: "1",
                    suggestedAmounts: [],
                    amountLimit: AmountRange(min: AccountCurrency.zero, max: AccountCurrency.zero),
                    isNeedOtp: true
                ),
                preTask: .none
            ),
            onTapChannel: { _ in }
        )
    }
    .environment(\.theme, .default)
}
