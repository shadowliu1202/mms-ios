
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
    var body: some View {
        Text("IdentityVerificationView!")
    }
}
