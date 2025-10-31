import SwiftUI
import Theming

struct GradientButton: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled: Bool

    var cornerRadius: CGFloat = 16

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .foregroundStyle(.themeColor(for: .onGradientButton))
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [.buttonGradientStart, .buttonGradientEnd]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(.themeColor(for: .border), lineWidth: 1)
                    }
                    .opacity(isEnabled ? 1.0 : 0.5)
                    .shadow(color: .black.opacity(0.25), radius: 1.5, x: 0, y: 1)
            )
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

#Preview {
    VStack(spacing: 20) {
        Button(
            action: {},
            label: {
                Text("Press Me").padding(10)
            }
        )
        .buttonStyle(.gradient(cornerRadius:16))
        .frame(width: 150)

        Button(
            action: {},
            label: {
                Text("Press Me").padding(10)
            }
        )
        .buttonStyle(.gradient(cornerRadius:8))
        .frame(width: 150)
        .disabled(true)
    }
    .environment(\.theme, .default)
}

extension ButtonStyle where Self == GradientButton {
    static func gradient(cornerRadius: CGFloat = 16) -> GradientButton {
        self.init(cornerRadius: cornerRadius)
    }
}
