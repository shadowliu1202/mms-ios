import SwiftUI

private struct RestrictTextModifier: ViewModifier {
    @Binding var text: String?
    let validate: (String) -> Bool

    func body(content: Content) -> some View {
        content
            .onChange(of: text ?? "") { oldValue, newValue in
                if validate(newValue) {
                    self.text = newValue
                } else {
                    self.text = oldValue
                }
            }
    }
}

extension View {
    func numericOnly(text: Binding<String?>) -> some View {
        modifier(RestrictTextModifier(text: text, validate: { $0.allSatisfy(\.isNumber) }))
    }

    func maxInputLength(text: Binding<String?>, _ length: Int) -> some View {
        modifier(RestrictTextModifier(text: text, validate: { $0.count <= length }))
    }
}
