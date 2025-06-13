import SwiftUI

struct ToolbarView: View {
    var title: String
    var iconAction: () -> Void
    
    var body: some View {
        HStack {
            Button(action: iconAction) {
                Image(systemName: "line.horizontal.3")
                    .font(.title2).foregroundColor(.green)
            }
            Spacer()
        }
        .background(Color.white)
        .overlay(
            Text(title)
                .font(.headline)
        )
    }
}
