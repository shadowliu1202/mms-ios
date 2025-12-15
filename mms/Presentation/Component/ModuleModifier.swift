import SwiftUI

extension View {
    func primaryBlock() -> some View {
        modifier(PrimaryModuleModifier())
    }

    func secondaryBlock() -> some View {
        modifier(SecondaryModuleModifier())
    }
}

private struct PrimaryModuleModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                LinearGradient(
                    stops: [
                        Gradient.Stop(color: Color(red: 0.27, green: 0.64, blue: 0.9), location: 0.00),
                        Gradient.Stop(color: Color(red: 0.27, green: 0.48, blue: 0.9), location: 1.00),
                    ],
                    startPoint: UnitPoint(x: 0.5, y: 0),
                    endPoint: UnitPoint(x: 0.5, y: 1)
                )
            )
            .cornerRadius(24)
            .shadow(color: .black.opacity(0.1), radius: 1.5, x: 0, y: 2)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .inset(by: 0.5)
                    .stroke(.black.opacity(0.1), lineWidth: 1)
            )
    }
}

private struct SecondaryModuleModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                LinearGradient(
                    stops: [
                        Gradient.Stop(color: Color(red: 0.96, green: 0.96, blue: 0.96), location: 0.00),
                        Gradient.Stop(color: Color(red: 0.9, green: 0.91, blue: 0.94), location: 1.00),
                    ],
                    startPoint: UnitPoint(x: 0.5, y: 0),
                    endPoint: UnitPoint(x: 0.5, y: 1)
                )
            )
            .cornerRadius(24)
            .shadow(color: .black.opacity(0.1), radius: 1.5, x: 0, y: 2)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .inset(by: 0.5)
                    .stroke(.black.opacity(0.1), lineWidth: 1)
            )
    }
}

#Preview {
    VStack {
        VStack {
            Text("preivew")
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .primaryBlock()
        VStack {
            Text("preivew")
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .secondaryBlock()
    }
    .environment(\.theme, .default)
}
