import SwiftUI

struct Fill: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled: Bool

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .foregroundColor(isEnabled ? .greyScaleWhite : .greyScaleWhite.opacity(0.4))
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .foregroundColor(isEnabled ? .primaryDefault : .primaryDefault.opacity(0.3))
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
        .buttonStyle(.fill)
        .frame(width: 150)

        Button(
            action: {},
            label: {
                Text("Press Me").padding(10)
            }
        )
        .buttonStyle(.fill)
        .frame(width: 150)
        .disabled(true)
    }
}

extension ButtonStyle where Self == Fill {
    static var fill: Fill { self.init() }
}
