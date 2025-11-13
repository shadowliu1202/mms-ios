import SwiftUI

extension View {
    func promotionDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: PromotionView.Destination.self) { _ in
            PromotionView(isDrawerOpen: isDrawerOpen)
        }
    }
}

struct PromotionView: View {
    struct Destination: Hashable {}

    @Binding var isDrawerOpen: Bool
    @Environment(\.backToHome) var backToHome

    var body: some View {
        ScrollView {
            Text("PromotionView")
        }
        .menuTopBar(onTapLogo: { backToHome() }, isDrawerOpen: $isDrawerOpen) {
            MenuBalanceView()
        }
    }
}

#Preview {
    PromotionView(isDrawerOpen: .constant(false))
}
