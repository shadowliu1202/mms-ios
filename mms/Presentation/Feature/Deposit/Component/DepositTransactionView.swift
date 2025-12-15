import Foundation
import shared
import SwiftUI

struct DepositTransactionView: View {
    @Environment(\.brandDateFormatter) var formatter
    let log: DepositTransaction
    let action: (DepositTransaction) -> Void

    var body: some View {
        Button { action(log) } label: {
            VStack(alignment: .center, spacing: 8) {
                HStack {
                    Image(log.status.image())
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: 16, height: 16)
                        .foregroundStyle(log.status.style())
                    Text(formatter.format(log.createdDate, using: .dateTime))
                        .lineLimit(1)
                        .fixedSize()
                        .foregroundStyle(.themeColor(for: .textSecondary))
                    Spacer()
                    Text(log.status.key())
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
                    Text(log.actualAmount.formatString())
                        .fontWeight(.medium)
                        .lineLimit(1)
                        .fixedSize()
                }
                .foregroundStyle(.themeColor(for: .textPrimary))
            }
            .themeFont(.callout)
            .padding(12)
            .background(.themeColor(for: .background))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.2), radius: 1.5, x: 0, y: 1)
            .shadow(color: .black.opacity(0.1), radius: 0.5, x: 0, y: 0)
            .shadow(color: .black.opacity(0.25), radius: 0.5, x: 0, y: 0)
        }
    }
}

private extension DepositTransaction.Status {
    func key() -> LocalizedStringKey {
        switch self {
        case .succeeded:
            "common_success"
        case .failed:
            "common_reject"
        case .canceled:
            fatalError()
        case .processing:
            "common_pending"
        case .documentRequired:
            "common_floating_2"
        }
    }

    func image() -> ImageResource {
        switch self {
        case .succeeded:
            .Status.succeeded
        case .failed:
            .Status.failed
        case .canceled:
            .Status.canceled
        case .processing:
            .Status.processing
        case .documentRequired:
            .Status.pending
        }
    }

    func style() -> some ShapeStyle {
        switch self {
        case .succeeded:
            Color.themeColor(for: .statusSuccess)
        case .failed:
            Color.themeColor(for: .statusFailed)
        case .canceled:
            fatalError()
        case .processing:
            Color.themeColor(for: .statusInfo)
        case .documentRequired:
            Color.themeColor(for: .statusWarning)
        }
    }
}

#Preview {
    DepositTransactionView(
        log: .init(
            displayId: "DEP-12345689",
            status: .succeeded,
            isFee: true,
            actualAmount: .zero,
            actualAmountWithoutFee: .zero,
            requestAmount: .zero,
            createdDate: .companion.DISTANT_FUTURE,
            updatedDate: .companion.DISTANT_FUTURE
        )
    ) { _ in }
        .environment(\.theme, .default)
}
