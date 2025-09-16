import SwiftUI

struct P2pScreen: View {
    @Binding var isDrawerOpen: Bool
    @Environment(\.navigator) var navigator
    @Environment(\.backToHome) var backToHome

    var body: some View {
        VStack {
            Spacer()
            Text("P2pScreen")
                .padding(.horizontal, 8)
                .padding(.vertical, 12)
                .foregroundStyle(.gray)
            Spacer()
        }
        .padding(.horizontal, 24)
        .menuTopBar(
            onTapLogo: { backToHome() },
            isDrawerOpen: $isDrawerOpen
        )
    }
}
