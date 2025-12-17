import SwiftUI

struct AmountTextField: View {
    @Environment(\.locale) var locale
    @FocusState private var isFocused: Bool
    @Binding var value: Decimal?

    var body: some View {
        TextField(
            "common_amount",
            value: $value,
            format: .number
                .precision(.fractionLength(0))
                .rounded(rule: .down)
                .grouping(.automatic)
                .locale(locale)
        )
        .focused($isFocused)
        .keyboardType(.decimalPad)
        .submitLabel(.done)
        .onSubmit {}
        .multilineTextAlignment(.trailing)
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.themeColor(for: .border), lineWidth: 2)
        }
        .background(
            LinearGradient(
                stops: [
                    Gradient.Stop(color: .black.opacity(0.05), location: 0.00),
                    Gradient.Stop(color: .black.opacity(0), location: 0.25),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .toolbar {
            if isFocused {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()

                    Button("common_done") {
                        isFocused = false
                    }
                }
            }
        }
    }
}
