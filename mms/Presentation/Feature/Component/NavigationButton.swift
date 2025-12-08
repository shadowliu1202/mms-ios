import SwiftUI

struct NavigationButton: View {
    let imageResource: ImageResource
    let action: () -> Void
    
    var body: some View {
        Button { action() }
            label: {
                Image(imageResource)
                    .renderingMode(.template)
                    .foregroundStyle(.themeColor(for: .textPrimary))
                    .padding(8)
                    .background(.themeColor(for: .background))
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.2), radius: 1.5, x: 0, y: 1)
                    .shadow(color: .black.opacity(0.25), radius: 1, x: 0, y: 0)
            }
    }
}

extension NavigationButton {
    static func close(_ action: @escaping () -> Void) -> some View {
        NavigationButton(imageResource: .close, action: action)
    }
    static func back(_ action: @escaping () -> Void) -> some View {
        NavigationButton(imageResource: .chevronLeft, action: action)
    }
}

#Preview {
    NavigationButton(imageResource: .close) {}
        .environment(\.theme, .default)
}
