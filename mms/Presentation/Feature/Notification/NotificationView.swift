import SwiftUI

extension View {
    func notificationDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: NotificationView.Destination.self) { _ in
            NotificationView(isDrawerOpen: isDrawerOpen)
        }
    }
}

struct NotificationView: View {
    struct Destination: Hashable {}

    @Binding var isDrawerOpen: Bool
    @Environment(\.backToHome) var backToHome

    var body: some View {
        ScrollView {
            Text("NotificationView")
        }
        .menuTopBar(onTapLogo: { backToHome() }, isDrawerOpen: $isDrawerOpen) {
            MenuBalanceView()
        }
    }
}

#Preview {
    NotificationView(isDrawerOpen: .constant(false))
}
