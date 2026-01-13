import Foundation
import shared
import SwiftUI

struct WithdrawalLogView: View {
    @Environment(\.brandDateFormatter) var formatter
    let log: WithdrawalDto.Log
    let action: (WithdrawalDto.Log) -> Void

    var body: some View {
        Button { action(log) } label: {
            VStack(alignment: .center, spacing: 8) {
                HStack {
                    Image(log.status.iconResource)
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: 16, height: 16)
                        .foregroundStyle(log.status.style())
                    Text(formatter.format(log.createDate, using: .dateTime))
                        .lineLimit(1)
                        .fixedSize()
                        .foregroundStyle(.themeColor(for: .textSecondary))
                    Spacer()
                    Text(log.status.labelKey)
                        .lineLimit(1)
                        .foregroundStyle(log.status.style())
                        .fontWeight(.medium)
                }

                HStack {
                    Text(log.displayId)
                        .fontWeight(.medium)
                        .lineLimit(1)
                        .fixedSize()
                    Spacer()
                    Text(log.amount.formatString())
                        .fontWeight(.medium)
                        .lineLimit(1)
                        .fixedSize()
                }
                .foregroundStyle(.themeColor(for: .textPrimary))
            }
            .themeFont(.callout)
            .padding(12)
        }
        .buttonStyle(.outlinedShadow())
    }
}


#Preview {
    DepositLogView(
        log: .init(
            displayId: "DEP-12345689",
            status: .succeeded,
            amount: AccountCurrency.zero,
            createDate: .companion.DISTANT_FUTURE
        )
    ) { _ in }
        .environment(\.theme, .default)
}
