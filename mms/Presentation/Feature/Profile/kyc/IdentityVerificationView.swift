
import SwiftUI

extension View {
    func identityVerificationDestination() -> some View {
        navigationDestination(for: IdentityVerificationView.Destination.self) { _ in
            IdentityVerificationView()
        }
    }
}

struct IdentityVerificationView: View {
    struct Destination: Hashable {}
    @Environment(\.dismiss) var dismiss

    var body: some View {}
}

private struct IdentityVerificationContent: View {
    let onDismiss: () -> Void

    var body: some View {
        Scaffold {
            VStack(spacing: 0) {
                Image(.kyc)

                Spacer().height(12)

                Text("kyc_form_identity_verification")
                    .themeFont(.title)
                    .bold()

                Spacer().height(32)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .padding(.horizontal, 32)
        }
        .topBar(
            leadingView: { NavigationButton(imageResource: .close) { onDismiss() } },
            trailingView: { MenuBalanceView() }
        )
    }
}

#Preview {
    IdentityVerificationContent(
        onDismiss: {}
    )
    .environment(\.theme, .default)
}
