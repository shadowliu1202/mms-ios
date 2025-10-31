import SwiftUI

struct OtpTextFieldStyle<C: View>: TextFieldStyle {
    let trailingView: C

    func _body(configuration: TextField<Self._Label>) -> some View {
        HStack {
            configuration
                .padding(.horizontal, 8)
            trailingView
        }
        .frame(height: 48)
        .padding(.horizontal, 8)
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
    }
}
