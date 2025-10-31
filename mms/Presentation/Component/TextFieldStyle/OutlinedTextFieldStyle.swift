import SwiftUI
import Theming

struct OutlinedTextFieldStyle: TextFieldStyle {
    var title: LocalizedStringKey = ""
    var placeholder: LocalizedStringKey? = nil
    var prefix: String? = nil
    var text: String? = ""
    var hasError: Bool = false
    var trailingView: (any View)? = nil
    @FocusState var isFocused: Bool
    func _body(configuration: TextField<Self._Label>) -> some View {
        HStack {
            ZStack(alignment: .leading) {
                Text(title)
                    .foregroundStyle(.themeColor(for: .textTertiary))
                    .themeFont(shouldRaiseLabel() ? .caption : .headline)
                    .offset(y: shouldRaiseLabel() ? -10 : 0)
                    .animation(.easeInOut(duration: 0.1), value: shouldRaiseLabel())
                HStack {
                    if let prefix, shouldRaiseLabel() {
                        Text(prefix)
                    }

                    ZStack(alignment: .leading) {
                        configuration
                        if let placeholder, shouldRaiseLabel(), text?.isEmpty ?? true {
                            Text(placeholder)
                                .foregroundStyle(.themeColor(for: .textTertiary))
                        }
                    }
                }
                .focused($isFocused)
                .offset(y: shouldRaiseLabel() ? 10 : 0)
            }
            
            if let trailingView {
                AnyView(trailingView)
            }
        }
        .frame(height: 58)
        .padding(.horizontal, 18)
        .overlay {
            let style: ThemeColorStyle = if !isFocused, !hasError {
                .border
            } else if hasError {
                .statusFailed
            } else {
                .primary
            }
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.themeColor(for: style), lineWidth: 2)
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
    }

    private func shouldRaiseLabel() -> Bool {
        isFocused || (text != nil && !text!.isEmpty)
    }
}
