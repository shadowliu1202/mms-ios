import Foundation
import SwiftUI

extension View {
    func termsDestination() -> some View {
        navigationDestination(for: TermsView.Destination.self, destination: { _ in TermsView() })
    }
}

struct TermsView: View {
    struct Destination: Hashable {}
    @Environment(\.navigator) var navigator

    var body: some View {
        Button("pop to root") {
            navigator.popToRoot()
        }
    }
}
