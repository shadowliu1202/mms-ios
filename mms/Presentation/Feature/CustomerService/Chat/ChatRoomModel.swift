import Combine
import Factory
import Foundation
import shared

@Observable
final class ChatRoomModel: EventPublisher<ChatRoomModel.Event> {
    enum Event {
        case closed(roomId: String, hasSurvey: Bool)
    }

    @ObservationIgnored @Injected(\.networkConfig) private var networkConfig
    @ObservationIgnored @Injected(\.csClientAdapter) private var csClientAdapter
    @ObservationIgnored @Injected(\.csMarketingAdapter) private var csMarketingAdapter

    private(set) var isProcessing = false
    private(set) var chatRoom: CustomerServiceDTO.ChatRoom? = nil
    private(set) var advertisements: [CsAdvertisement] = []
    private var closing: Bool = false

    private var cancellables = Set<AnyCancellable>()
    private var debounceTask: Task<Void, Never>?

    override init() {
        super.init()
        csClientAdapter.refreshChatRoom()
            .assertNoFailure()
            .sink { [unowned self] chatRoom in
                if !chatRoom.roomId.isEmpty, chatRoom.status is Connection.StatusClose {
                    Task {
                        guard !closing else { return }

                        isProcessing = true
                        if try await csClientAdapter.hasExitSurvey() {
                            await processClose(hasSurvey: true)
                        }
                        isProcessing = false
                    }
                }

                self.chatRoom = chatRoom
            }
            .store(in: &cancellables)
    }

    func initialize() async {
        do {
            advertisements = try await csMarketingAdapter.getAdvertisement()
        } catch {}
    }

    func sendMessage(_ message: String) {
        Task {
            try await csClientAdapter.send(message: message)
        }
    }

    func sendImage(_ identifiers: [String]) {
        Task {
            do {
                try await csClientAdapter.send(images: identifiers)
            } catch {
                print(error)
            }
        }
    }

    func typing(_ message: String) {
        debounceTask?.cancel()
        debounceTask = Task {
            do {
                try await Task.sleep(for: .milliseconds(300))
                try await csClientAdapter.typing(message: message)
            } catch {}
        }
    }

    func markAllRead() {
        Task {
            do {
                try await csClientAdapter.markRead()
            } catch {}
        }
    }

    func close() {
        Task {
            isProcessing = true
            try await processClose(hasSurvey: csClientAdapter.hasExitSurvey())
            isProcessing = false
        }
    }

    func getImageHost() -> String {
        return networkConfig.host
    }

    private func processClose(hasSurvey: Bool) async {
        do {
            closing = true
            let roomId = try await csClientAdapter.close()
            publisher = .event(.closed(roomId: roomId, hasSurvey: hasSurvey))
        } catch {
            closing = false
            publisher = .error(error)
        }
    }
}
