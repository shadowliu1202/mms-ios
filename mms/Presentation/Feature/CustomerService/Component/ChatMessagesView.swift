import shared
import SwiftUI

struct ChatMessagesView: View {
    @Environment(\.brandDateFormatter) var formatter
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
                        let displayTime = if let createTime = message.createTime { formatter.format(createTime, using: .dateTime) } else { "" }
                        Text(displayTime)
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
