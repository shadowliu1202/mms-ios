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
    @EnvironmentObject private var mmsViewModel: MmsViewModel

    var body: some View {
        Button("pop to root") {
            navigator.popToRoot()
        }

        Button("login") {
            Task {
                await mmsViewModel.login()
            }
        }
    }
}
