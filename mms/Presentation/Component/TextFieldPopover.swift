import SwiftUI

private struct TextFieldPopoverModifier<HintContent: View>: ViewModifier {
    @FocusState private var isFocused: Bool
    @State private var isPresented: Bool = false

    let shouldDisplayHint: Bool
    let textContent: String?
    let backgroundColor: any ShapeStyle
    let hintContent: HintContent

    func body(content: Content) -> some View {
        content
            .focused($isFocused)
            .onSubmit {
                isPresented = false
            }
            .onChange(of: isFocused) {
                if isFocused, shouldDisplayHint { isPresented = true }
            }
            .onChange(of: textContent) {
                isPresented = isFocused && shouldDisplayHint
            }
            .popover(isPresented: $isPresented) {
                AnyView(
                    hintContent
                        .presentationCompactAdaptation(.popover)
                        .presentationBackground(backgroundColor)
                )
            }
            .presentationCompactAdaptation(.popover)
    }
}

extension View {
    func textFieldPopover(
        shouldDisplayHint: Bool,
        textContent: String?,
        backgroundColor: any ShapeStyle,
        @ViewBuilder hintContent: @escaping () -> some View
    ) -> some View {
        modifier(
            TextFieldPopoverModifier(
                shouldDisplayHint: shouldDisplayHint,
                textContent: textContent,
                backgroundColor: backgroundColor,
                hintContent: hintContent()
            )
        )
    }
}
