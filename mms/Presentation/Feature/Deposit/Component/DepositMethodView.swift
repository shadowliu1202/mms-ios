import Foundation
import shared
import SwiftUI

struct DepositMethodView: View {
    let method: DepositMethod
    let action: (DepositMethod) -> Void

    var body: some View {
        Button { action(method) } label: {
            HStack(alignment: .center, spacing: 8) {
                Image(method.onlineBankImage)
                VStack(alignment: .leading, spacing: 2) {
                    Text(method.name)
                        .themeFont(.body)
                        .bold()
                    Text(
                        "\(method.amountLimit.min.description())~\(method.amountLimit.max.description()) \(method.amountLimit.min.simpleName)"
                    )
                    .themeFont(.callout)
                }
                .foregroundStyle(.themeColor(for: .textPrimary))

                Spacer()
                Image(.chevronRight)
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .textTertiary))
                    .frame(width: 16, height: 16)
            }
            .padding(12)
        }
        .buttonStyle(.outlinedShadow())
    }
}

#Preview {
    DepositMethodView(
        method: .init(
            id: "1",
            name: "GCash",
            amountLimit: .init(min: AccountCurrency.zero, max: AccountCurrency.zero),
            firstDepositMinAmount: .zero,
            suggestedAmount: [],
            sort: 1
        )
    ) { _ in }
        .environment(\.theme, .default)
}
