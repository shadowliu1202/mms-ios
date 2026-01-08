import SwiftUI

struct FilterContainer<Content: View>: View {
    @State var isExpanded: Bool = false
    let image: ImageResource
    let key: LocalizedStringKey
    let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(image)
                    .renderingMode(.template)
                    .frame(width: 24, height: 24)

                Text(key)
                    .themeFont(.headline)
                    .bold()
                    .frame(maxWidth: .infinity, alignment: .leading)

                Image(.Filter.plus)
                    .renderingMode(.template)
                    .rotationEffect(.degrees(isExpanded ? 45 : 0))
            }
            .foregroundStyle(.themeColor(for: .onPrimary))
            .padding(16)
            .contentShape(Rectangle())
            .onTapGesture { withAnimation { isExpanded.toggle() } }

            if isExpanded {
                content()
            }
        }
        .background(background())
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.25), radius: 1.5, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .inset(by: 0.5)
                .stroke(borderColor(), lineWidth: 1)
        )
    }

    func borderColor() -> Color {
        .black.opacity(isExpanded ? 0.1 : 0.25)
    }

    func background() -> LinearGradient {
        if isExpanded {
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 0.27, green: 0.48, blue: 0.9), location: 0.00),
                    Gradient.Stop(color: Color(red: 0.27, green: 0.64, blue: 0.9), location: 1.00),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
        } else {
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 0.27, green: 0.64, blue: 0.9), location: 0.00),
                    Gradient.Stop(color: Color(red: 0.27, green: 0.48, blue: 0.9), location: 1.00),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
        }
    }
}
