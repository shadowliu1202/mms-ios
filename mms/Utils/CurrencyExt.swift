import shared

// private fun AccountCurrency.Companion.zero(): AccountCurrency {
//    return FiatFactory.zero()
// }

extension AccountCurrency {
    static let zero: AccountCurrency = FiatFactory.shared.zero()
}

extension ICurrencyUnit {
    func formatString(_ sign: FormatPattern.Sign = .normal) -> String {
        self.formatString(sign: sign)
    }
}
