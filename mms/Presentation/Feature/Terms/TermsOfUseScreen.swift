import SwiftUI

extension View {
    func termsOfUseDestination() -> some View {
        navigationDestination(for: TermsOfUseScreen.Destination.self) { _ in
            TermsOfUseScreen()
        }
    }
}

struct TermsOfUseScreen: View {
    struct Destination: Hashable {}

    @Environment(\.dismiss) var dismiss

    var body: some View {
        Scaffold {
            VStack(alignment: .leading, spacing: 0) {
                Text("term_terms_of_use_1")
                    .themeFont(.title2)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))

                TermsView(terms: TermModel.termOfUse)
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
    TermsOfUseScreen()
        .environment(\.theme, .default)
}
