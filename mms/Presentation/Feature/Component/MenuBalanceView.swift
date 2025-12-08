import shared
import SwiftUI

struct MenuBalanceView: View {
    @Environment(\.isLoggedIn) var isLoggedIn
    @Environment(\.balance) var balance
    @AppStorage("displayBalance") var displayBalance = true

    var body: some View {
        if isLoggedIn {
            HStack(alignment: .center, spacing: 2) {
                Text(String(stringLiteral: "₱"))
                    .foregroundStyle(isBalanceZero ? .themeColor(for: .statusWarning) : .themeColor(for: .textPrimary))
                if displayBalance {
                    if let balance {
                        Text(balance.description)
                    } else {
                        ProgressView()
                    }
                }
            }
            .themeFont(.callout)
            .bold()
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .frame(height: 32, alignment: .leading)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.black.opacity(0.25), lineWidth: 0.5)
            )
        }
    }

    var isBalanceZero: Bool {
        balance?.bigAmount == BignumBigDecimal.companion.ZERO
    }
}

#Preview {
    MenuBalanceView()
        .environment(\.balance, nil)
        .environment(\.theme, .default)
}

#Preview {
    MenuBalanceView()
        .environment(\.balance, FiatFactory.shared.create(supportLocale: Philippines(), amount: "0"))
        .environment(\.theme, .default)
}

#Preview {
    MenuBalanceView()
        .environment(\.balance, FiatFactory.shared.create(supportLocale: Philippines(), amount: "9999"))
        .environment(\.theme, .default)
}
