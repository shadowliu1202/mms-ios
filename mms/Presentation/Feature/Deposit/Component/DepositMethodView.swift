import Foundation
import shared
import SwiftUI

struct DepositMethodView: View {
    let method: DepositMethod
    let action: (DepositMethod) -> Void

    var body: some View {
        Button { action(method) } label: {
            HStack(alignment: .center, spacing: 8) {
                Image(onlineBankImage())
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
            .background(.themeColor(for: .background))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.2), radius: 1.5, x: 0, y: 1)
            .shadow(color: .black.opacity(0.1), radius: 0.5, x: 0, y: 0)
            .shadow(color: .black.opacity(0.25), radius: 0.5, x: 0, y: 0)
        }
    }

    private func onlineBankImage() -> ImageResource {
        switch method.id {
        case "bc360a42-cd16-4fac-add6-5d8cddb52dfd": .OnlineBank.gCash
        case "2cd62b0c-db59-4f37-b518-1d249f53e684": .OnlineBank.UBP
        case "9aa1bc1f-ced7-44ad-9b19-8d0a2fb77f71": .OnlineBank.RCBC
        case "96b46cd1-8fc8-4378-9e99-29d9be59ad11": .OnlineBank.maya
        case "49ebbb41-bb92-4fea-a388-eaf5d1891a52": .OnlineBank.BDO
        default: .OnlineBank.default
        }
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
    ) { _ in}
        .environment(\.theme, .default)
}
