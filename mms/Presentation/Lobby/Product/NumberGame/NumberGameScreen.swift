import SwiftUI

struct NumberGameScreen: View {
    @Binding var isDrawerOpen: Bool
    @Environment(\.navigator) var navigator

    var body: some View {
        VStack {
            ToolbarView(title: "NumberGameScreen", iconAction: {
                isDrawerOpen.toggle()
            })

            Spacer()
            Text("NumberGameScreen")
                .padding(.horizontal, 8)
                .padding(.vertical, 12)
                .foregroundStyle(.gray)
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}
