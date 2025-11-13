import SwiftUI

extension View {
    func depositDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: DepositView.Destination.self) { _ in
            DepositView(isDrawerOpen: isDrawerOpen)
        }
    }
}

struct DepositView: View {
    struct Destination: Hashable {}

    @Binding var isDrawerOpen: Bool
    @Environment(\.backToHome) var backToHome

    var body: some View {
        ScrollView {
            Text("DepositView")
        }
        .menuTopBar(onTapLogo: { backToHome() }, isDrawerOpen: $isDrawerOpen) {
            MenuBalanceView()
        }
    }
}

#Preview {
    DepositView(isDrawerOpen: .constant(false))
        .environment(\.theme, .default)
}
