import SwiftUI

extension View {
    func profileDestination() -> some View {
        navigationDestination(for: ProfileView.Destination.self) { _ in
            ProfileView()
                .identityVerificationDestination()
        }
    }
}

struct ProfileView: View {
    struct Destination: Hashable {}
    var body: some View {
        Text("ProfileView!")
    }
}
