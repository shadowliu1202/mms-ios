import Combine
import Factory
import Foundation
import shared

@Observable
class ChatHistoryModel: EventPublisher<ChatHistoryModel.Event> {
    enum Event{}
    @ObservationIgnored @Injected(\.csHistoryAdapter) private var csHistoryAdapter
    @ObservationIgnored @Injected(\.networkConfig) private var networkConfig

    private(set) var chats: [CustomerServiceDTO.ChatMessage]?

    func initialize(by roomId: RoomId) async {
        do {
            chats = try await csHistoryAdapter.getHistory(roomId: roomId)
        } catch {
            publisher = .error(error)
        }
    }
    
    func getImageHost() -> String {
        return networkConfig.host
    }
}
