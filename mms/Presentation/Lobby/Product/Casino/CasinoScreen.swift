import SwiftUI

struct CasinoScreen: View {
    @Binding var isDrawerOpen: Bool
    @Environment(\.navigator) var navigator

    var body: some View {
        VStack {
            ToolbarView(title: "CasinoScreen", iconAction: {
                isDrawerOpen.toggle()
            })

            Spacer()
            Text("CasinoScreen")
                .padding(.horizontal, 8)
                .padding(.vertical, 12)
                .foregroundStyle(.gray)
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}
