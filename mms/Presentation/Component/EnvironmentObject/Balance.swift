import SwiftUI
import shared

struct BalanceKey: EnvironmentKey {
    static let defaultValue: AccountCurrency? = nil
}

extension EnvironmentValues {
    var balance: AccountCurrency? {
        get { self[BalanceKey.self] }
        set { self[BalanceKey.self] = newValue }
    }
}
