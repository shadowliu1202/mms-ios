import SwiftUI

extension View {
    func agreementDeclinedDestination() -> some View {
        navigationDestination(for: AgreementDeclinedScreen.Destination.self) { _ in
            AgreementDeclinedScreen()
        }
    }
}

struct AgreementDeclinedScreen: View {
    private static let agreementURL: String = "app://agreement"
    struct Destination: Hashable {}
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        Scaffold(isScrollable: false) {
            VStack(alignment:.center) {
                Image(.Logo.mini)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 96)

                Spacer().height(32)

                Text(clickableString())
                    .themeFont(.body)
                    .environment(\.openURL, OpenURLAction { url in
                        switch url.absoluteString {
                        case AgreementDeclinedScreen.agreementURL:
                            dismiss()
                            return .handled
                        default:
                            return .systemAction
                        }
                    })
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .navigationBarHidden(true)
    }

    private func clickableString() -> AttributedString {
        var attributed = AttributedString(localized: "term_agreement_decline_1")

        if let range = attributed.range(of: String(localized: "term_agreement_decline_1_highlight")) {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = .body.bold()
            attributed[range].link = URL(string: AgreementDeclinedScreen.agreementURL)!
        }

        return attributed
    }
}

#Preview {
    AgreementDeclinedScreen()
        .environment(\.theme, .default)
}
