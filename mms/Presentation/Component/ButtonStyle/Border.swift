import SwiftUI

struct Border: ButtonStyle {
    func makeBody(configuration: Self.Configuration) -> some View {
        ButtonStyleContent { isEnabled in
            configuration.label
                .foregroundColor(isEnabled ? .primaryDefault :.textSecondary)
                .stroke(color: .textSecondary, cornerRadius: 8)
                .opacity(configuration.isPressed ? 0.8 : 1.0)
        }
    }
}

#Preview {
    VStack {
        Button(
            action: {
            },
            label: {
                Text("Press Me")
                    .padding(10)
            })
            .buttonStyle(.border)

        Button(
            action: {
            },
            label: {
                Text("Press Me")
                    .padding(10)
            })
            .buttonStyle(.border)
            .disabled(true)
    }
}

extension ButtonStyle where Self == Border {
    static var border: Border { self.init() }
}
