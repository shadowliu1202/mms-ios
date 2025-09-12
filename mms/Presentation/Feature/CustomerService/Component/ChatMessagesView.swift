import SwiftUI
import shared

struct ChatMessagesView: View {
    let host: String
    let messages: [CustomerServiceDTO.ChatMessage]
    var body: some View {
        ForEach(messages, id: \.id) { message in
            ZStack {
                switch message.speaker.type {
                case .player, .cs:
                    ChatContainer(datetime: message.createTime, type: message.speaker.toContainerPosition()) {
                        MessageContent(host: host, message: message)
                            .font(.system(size: 14))
                            .foregroundStyle(.greyScaleDefault)
                    }
                case .system:
                    VStack {
                        Text(message.createTime?.toDate().toDateTimeString() ?? "")
                        MessageContent(host: host, message: message)
                            .font(.system(size: 12))
                            .foregroundStyle(.greyScaleWhite)
                    }
                }
            }
            .id(message.id)
        }
    }
}

private extension CustomerServiceDTO.Speaker {
    func toContainerPosition() -> ChatMessagesView.ChatContainer.Position {
        switch type {
        case .player:
            .right
        case .cs:
            .left
        case .system:
            fatalError()
        }
    }
}
