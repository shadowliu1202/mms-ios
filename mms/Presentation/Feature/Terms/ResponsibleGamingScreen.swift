import SwiftUI

extension View {
    func responsibleGamingDestination() -> some View {
        navigationDestination(for: ResponsibleGamingScreen.Destination.self) { _ in
            ResponsibleGamingScreen()
        }
    }
}

struct ResponsibleGamingScreen: View {
    struct Destination: Hashable {}

    @Environment(\.dismiss) var dismiss

    var body: some View {
        Scaffold {
            VStack(alignment: .leading, spacing: 0) {
                Text("term_responsible_gaming_1")
                    .themeFont(.title2)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))

                TermsView(terms: TermModel.responsibleGaming)
            }
            .padding(.horizontal, 32)
        }
        .topBar(
            leadingView: {
                NavigationButton(imageResource: .chevronLeft) { dismiss() }
            }
        )
    }
}

#Preview {
    ResponsibleGamingScreen()
        .environment(\.theme, .default)
}
