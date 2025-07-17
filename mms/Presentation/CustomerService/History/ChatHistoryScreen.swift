import shared
import SwiftUI

extension View {
    func chatHistoryDestination() -> some View {
        navigationDestination(for: ChatHistoryScreen.Destination.self) { destination in
            ChatHistoryScreen(roomId: destination.roomId)
        }
    }
}

struct ChatHistoryScreen: View {
    struct Destination: Hashable {
        let roomId: RoomId
    }

    let roomId: RoomId
    @Environment(\.dismiss) var dismiss
    @Environment(\.handleError) var handleError
    @State private var model: ChatHistoryModel = .init()

    var body: some View {
        ChatHistoryView(
            host: model.getImageHost(),
            messages: model.chats,
            onPopBack: { dismiss() }
        )
        .task { await model.initialize(by: roomId) }
        .onConsume(model, handleError)
    }
}

struct ChatHistoryView: View {
    let host: String
    let messages: [CustomerServiceDTO.ChatMessage]?
    let onPopBack: () -> Void
    var body: some View {
        ScrollView {
            ChatMessagesView(host: "", messages: messages ?? [])
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 30)
        }
        .background(.greyScaleChatWindow)
        .lobbyTopBar(
            navigationButton: .init(type: .back, action: { onPopBack() }),
            title: "customerservice_history_title"
        )
    }
}

private let messages: [CustomerServiceDTO.ChatMessage] = (0 ..< 10).map { index in
    createChat(by: index)
}

private func createChat(by index: Int) -> CustomerServiceDTO.ChatMessage {
    let speaker: CustomerServiceDTO.Speaker = switch index % 2 {
    case 0: .init(type: .cs, name: "cs")
    default: .init(type: .player, name: "player")
    }
    return .init(
        id: index.description,
        speaker: speaker,
        createTime: KInstant.companion.DISTANT_FUTURE,
        contents: [
            .init(
                id: "0",
                type: .text,
                text: "test1",
                textAttributes: Attributes(
                    align: nil,
                    background: nil,
                    bold: true,
                    color: nil,
                    font: nil,
                    image: nil,
                    italic: true,
                    link: nil,
                    size: nil,
                    underline: true
                ),
                image: nil
            ),
            .init(
                id: "2",
                type: .text,
                text: "link",
                textAttributes: Attributes(
                    align: nil,
                    background: nil,
                    bold: true,
                    color: nil,
                    font: nil,
                    image: nil,
                    italic: true,
                    link: "https://www.google.com",
                    size: nil,
                    underline: true
                ),
                image: nil
            ),
        ],
        isProcessing: false
    )
}

#Preview {
    ChatHistoryView(
        host: "",
        messages: messages,
        onPopBack: {}
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
