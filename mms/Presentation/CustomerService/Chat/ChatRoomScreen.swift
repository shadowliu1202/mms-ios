import PhotosUI
import shared
import SwiftUI

extension View {
    func chatDestination() -> some View {
        navigationDestination(for: ChatRoomScreen.Destination.self) { _ in
            ChatRoomScreen()
        }
    }
}

struct ChatRoomScreen: View {
    struct Destination: Hashable {}
    @Environment(\.closeCs) var closeCs
    @Environment(\.navigator) var navigator
    @Environment(\.handleError) var handleError

    @State private var model = ChatRoomModel()

    var body: some View {
        ChatRoomView(
            isProcessing: model.isProcessing,
            host: model.getImageHost(),
            advertisements: model.advertisements,
            status: model.chatRoom?.status,
            readMessages: model.chatRoom?.readMessage,
            unreadMessages: model.chatRoom?.unReadMessage,
            onSendImage: { model.sendImage($0.compactMap(\.itemIdentifier)) },
            onSendText: { model.sendMessage($0) },
            onTextChange: { model.typing($0) },
            onMarkRead: { model.markAllRead() },
            onMinimize: { closeCs() },
            onClose: { model.close() }
        )
        .task {
            await model.initialize()
        }
        .onConsume(model, handleError) { event in
            switch event {
            case let .closed(roomId: roomId, hasSurvey: hasSurvey):
                if hasSurvey {
                    navigator.append(ExitSurveyScreen.Destination(roomId: roomId))
                } else {
                    closeCs()
                }
            }
        }
    }
}

private let BottomIndicatorId: String = "bottom-indicator"

struct ChatRoomView: View {
    let isProcessing: Bool
    let host: String
    let advertisements: [CsAdvertisement]
    let status: Connection.Status?
    let readMessages: [CustomerServiceDTO.ChatMessage]?
    let unreadMessages: [CustomerServiceDTO.ChatMessage]?
    let onSendImage: ([PhotosPickerItem]) -> Void
    let onSendText: (String) -> Void
    let onTextChange: (String) -> Void
    let onMarkRead: () -> Void
    let onMinimize: () -> Void
    let onClose: () -> Void

    @State private var lastVisibleChildId: String?
    @State private var isAtBottom: Bool = false
    @State private var showTerminateDialog: Bool = false

    var body: some View {
        ScrollViewReader { scrollViewProxy in
            if let readMessages, let unreadMessages {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        chats(by: readMessages)

                        if !unreadMessages.isEmpty {
                            unreadDivider()
                        }

                        chats(by: unreadMessages)

                        Color.clear.frame(height: 1)
                            .id(BottomIndicatorId)
                            .onAppear { isAtBottom = true }
                            .onDisappear { isAtBottom = false }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.horizontal, 30)
                }
                .overlay(alignment: .bottomTrailing) {
                    if !isAtBottom {
                        Button { withAnimation { scrollViewProxy.scrollTo(BottomIndicatorId) } } label: { Text("ScrollToBottom") }
                            .padding(18)
                    }
                }
                .onAppear { scrollToInitialPosition(using: scrollViewProxy) }
                .onChange(of: isAtBottom) { onMarkRead() }
                .onChange(of: readMessages) { if isAtBottom { withAnimation { scrollViewProxy.scrollTo(BottomIndicatorId) } } }
                .onChange(of: unreadMessages) { if isAtBottom { withAnimation { scrollViewProxy.scrollTo(BottomIndicatorId) } } }
            }
        }
        .background(.greyScaleChatWindow, ignoresSafeAreaEdges: .all)
        .navigationBarHidden(true)
        .safeAreaInset(edge: .top) {
            TopBar(host: host, advertisements: advertisements, onMinimize: onMinimize, onClose: { showTerminateDialog = true })
        }
        .safeAreaInset(edge: .bottom) {
            InputBar(onSendImage: onSendImage, onSendText: onSendText, onTextChange: onTextChange)
                .disabled(status is Connection.StatusClose)
        }
        .mmsDialog(
            isPresented: showTerminateDialog,
            title: "customerservice_chat_room_close_confirm_title",
            content: "customerservice_chat_room_close_confirm_content",
            leftAction: .init(
                text: "common_continue",
                onTrigger: { showTerminateDialog = false }
            ),
            rightAction: .init(
                text: "common_finish",
                onTrigger: {
                    showTerminateDialog = false
                    onClose()
                }
            )
        )
        .overlayLoadingCover(isVisible: isProcessing)
    }

    private func scrollToInitialPosition(using scrollViewProxy: ScrollViewProxy) {
        let lastId = readMessages?.last?.id ?? unreadMessages?.first?.id
        if let lastId {
            scrollViewProxy.scrollTo(lastId, anchor: .top)
        }
    }

    @ViewBuilder
    private func unreadDivider() -> some View {
        VStack(spacing: 24) {
            Text("customerservice_chat_room_unread_below")
                .font(.system(size: 12))
                .foregroundStyle(.greyScaleWhite)
                .frame(maxWidth: .infinity, alignment: .leading)

            Rectangle().fill(.textPrimary).frame(height: 1)
        }
    }

    @ViewBuilder
    private func chats(by messages: [CustomerServiceDTO.ChatMessage]) -> some View {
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
    func toContainerPosition() -> ChatRoomView.ChatContainer.Position {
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

private let previewImage: any HttpImage =
    StubImage(link: "https://plsn.com/site/wp-content/uploads/fig-2.-1920px-SMPTE_Color_Bars_16x9.png")

private let advertisements: [CsAdvertisement] = (0 ..< 3).map { _ in .init(image: previewImage, hyperlink: .init(url: "")) }

private let readMessages: [CustomerServiceDTO.ChatMessage] = (0 ..< 10).map { index in
    createChat(by: index)
}

private let unreadMessages: [CustomerServiceDTO.ChatMessage] = (11 ..< 20).map { index in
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

#Preview("Connection closed") {
    ChatRoomView(
        isProcessing: false,
        host: "",
        advertisements: advertisements,
        status: Connection.StatusClose(),
        readMessages: readMessages,
        unreadMessages: unreadMessages,
        onSendImage: { _ in },
        onSendText: { _ in },
        onTextChange: { _ in },
        onMarkRead: {},
        onMinimize: {},
        onClose: {}
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}

#Preview("Connection connected") {
    ChatRoomView(
        isProcessing: false,
        host: "",
        advertisements: advertisements,
        status: Connection.StatusConnected(),
        readMessages: readMessages,
        unreadMessages: unreadMessages,
        onSendImage: { _ in },
        onSendText: { _ in },
        onTextChange: { _ in },
        onMarkRead: {},
        onMinimize: {},
        onClose: {}
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}

#Preview("Processing") {
    ChatRoomView(
        isProcessing: true,
        host: "",
        advertisements: advertisements,
        status: Connection.StatusConnected(),
        readMessages: readMessages,
        unreadMessages: unreadMessages,
        onSendImage: { _ in },
        onSendText: { _ in },
        onTextChange: { _ in },
        onMarkRead: {},
        onMinimize: {},
        onClose: {}
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
