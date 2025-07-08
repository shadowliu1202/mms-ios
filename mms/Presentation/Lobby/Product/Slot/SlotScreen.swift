import SwiftUI

struct SlotScreen: View {
    @Binding var isDrawerOpen: Bool
    @Environment(\.navigator) var navigator

    var body: some View {
        VStack {
            ToolbarView(title: "SlotScreen", iconAction: {
                isDrawerOpen.toggle()
            })

            Spacer()
            Text("SlotScreen")
                .padding(.horizontal, 8)
                .padding(.vertical, 12)
                .foregroundStyle(.gray)
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}
