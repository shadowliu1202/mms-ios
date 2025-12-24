import SwiftUI

extension FilterDatePickerView {
    struct DirectionStyle: ButtonStyle {
        @Environment(\.isEnabled) var isEnabled: Bool

        func makeBody(configuration: Self.Configuration) -> some View {
            configuration.label
                .frame(height: 16)
                .padding(4)
                .contentShape(Rectangle())
                .opacity(configuration.isPressed ? 0.2 : 1.0)
                .opacity(!isEnabled ? 0.2 : 1.0)
        }
    }
}
