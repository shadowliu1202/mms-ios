import SwiftUI

struct P2pScreen: View {
    @Binding var isDrawerOpen: Bool
    @Environment(\.navigator) var navigator

    var body: some View {
        VStack {
            ToolbarView(title: "P2pScreen", iconAction: {
                isDrawerOpen.toggle()
            })

            Spacer()
            Text("P2pScreen")
                .padding(.horizontal, 8)
                .padding(.vertical, 12)
                .foregroundStyle(.gray)
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}
