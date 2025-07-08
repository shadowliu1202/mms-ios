import SwiftUI

struct SbkScreen: View {
    @Binding var isDrawerOpen: Bool
    @Environment(\.navigator) var navigator

    var body: some View {
        VStack {
            ToolbarView(title: "SbkScreen", iconAction: {
                isDrawerOpen.toggle()
            })

            Spacer()
            Text("SbkScreen")
                .padding(.horizontal, 8)
                .padding(.vertical, 12)
                .foregroundStyle(.gray)
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}
