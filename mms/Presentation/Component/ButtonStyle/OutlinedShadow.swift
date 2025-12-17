import SwiftUI
import Theming

struct OutlinedShadowButton: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled: Bool

    var cornerRadius: CGFloat = 16

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .background(.themeColor(for: .background))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.2), radius: 1.5, x: 0, y: 1)
            .shadow(color: .black.opacity(0.1), radius: 0.5, x: 0, y: 0)
            .shadow(color: .black.opacity(0.25), radius: 0.5, x: 0, y: 0)
            .opacity(configuration.isPressed ? 0.7 : 1.0)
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
        .buttonStyle(.outlinedShadow(cornerRadius: 16))
        .frame(width: 150)

        Button(
            action: {},
            label: {
                Text("Press Me").padding(10)
            }
        )
        .buttonStyle(.outlinedShadow(cornerRadius: 8))
        .frame(width: 150)
        .disabled(true)
    }
    .environment(\.theme, .default)
}

extension ButtonStyle where Self == OutlinedShadowButton {
    static func outlinedShadow(cornerRadius: CGFloat = 16) -> OutlinedShadowButton {
        self.init(cornerRadius: cornerRadius)
    }
}
