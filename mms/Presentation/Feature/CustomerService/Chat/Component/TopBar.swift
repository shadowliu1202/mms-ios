import SwiftUI
import shared

extension ChatRoomView {
    struct TopBar: View {
        
        let host: String?
        let advertisements: [CsAdvertisement]
        let onMinimize: () -> Void
        let onClose: () -> Void

        var body: some View {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Text("customerservice_chat_room_title")
                        .foregroundStyle(.greyScaleIcon)
                        .font(.system(size: 16, weight: .semibold))
                    Spacer()
                    Button(action: { onMinimize() }) {
                        Image(.chatMinimize)
                    }
                    Spacer().frame(width: 15)
                    Button(action: { onClose() }) {
                        Image(.chatClose)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 12)
                .background(.themeColor(for: .background))

                if let host, !advertisements.isEmpty {
                    AdBanner(host: host, items: advertisements)
                }
            }
        }
    }
}

#Preview {
    ChatRoomView.TopBar(
        host: "",
        advertisements: [
            .init(image: StubImage(), hyperlink: .init(url: "")),
            .init(image: StubImage(), hyperlink: .init(url: "")),
            .init(image: StubImage(), hyperlink: .init(url: "")),
        ],
        onMinimize: {},
        onClose: {}
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
