import shared
import SwiftUI

struct BalanceKey: EnvironmentKey {
    static let defaultValue: CurrencyUnit? = nil
}

struct RefreshBalanceKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    var balance: CurrencyUnit? {
        get { self[BalanceKey.self] }
        set { self[BalanceKey.self] = newValue }
    }
    
    var refreshBalance: () -> Void {
        get { self[RefreshBalanceKey.self] }
        set { self[RefreshBalanceKey.self] = newValue }
    }
}

extension View {
    public func onRefreshBalance(_ action: @escaping () -> Void) -> some View {
        environment(\.refreshBalance, action)
    }
}
