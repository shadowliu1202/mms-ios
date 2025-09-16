import SwiftUI

extension View {
    func privacyPolicyDestination() -> some View {
        navigationDestination(for: PrivacyPolicyScreen.Destination.self) { _ in
            PrivacyPolicyScreen()
        }
    }
}

struct PrivacyPolicyScreen: View {
    struct Destination: Hashable {}

    @Environment(\.dismiss) var dismiss

    var body: some View {
        Scaffold {
            VStack(alignment: .leading, spacing: 0) {
                Text("term_privacy_policy_1")
                    .themeFont(.title2)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))

                TermsView(terms: TermModel.privacyPolicy)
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
    PrivacyPolicyScreen()
        .environment(\.theme, .default)
}
