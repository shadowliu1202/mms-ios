import Combine
import Factory
import Foundation
import shared

@Observable
class CustomerServiceModel: EventPublisher<CustomerServiceModel.Event> {
    enum Event {
        case preSurvey, waiting, room, unavailable
    }

    @ObservationIgnored @Injected(\.csClientAdapter) private var csClientAdapter
    var hasChatRoom: Bool = false
    var unreadMessageCount: Int = 0

    private var cancellables = Set<AnyCancellable>()

    override init() {
        super.init()
        csClientAdapter.connection
            .receive(on: DispatchQueue.main)
            .assertNoFailure()
            .map {
                switch onEnum(of: $0) {
                case .close, .connected, .connecting:
                    true
                case .notExist:
                    false
                }
            }
            .sink { [unowned self] in hasChatRoom = $0 }
            .store(in: &cancellables)

        csClientAdapter.unReadMessages
            .receive(on: DispatchQueue.main)
            .assertNoFailure()
            .sink { [unowned self] in unreadMessageCount = $0.count }
            .store(in: &cancellables)
    }

    func initialize() async {
        do {
            let room = try await csClientAdapter.refreshChatRoom().firstOrThrow()

            switch onEnum(of: room.status) {
            case .close:
                publisher = .event(.room)
            case .connected:
                publisher = .event(.room)
            case .connecting:
                publisher = .event(.waiting)
            case .notExist:
                if try await csClientAdapter.hasPreChatSurvey() {
                    publisher = .event(.preSurvey)
                } else {
                    publisher = .event(.waiting)
                }
            }
        } catch {
            publisher = .event(.unavailable)
        }
    }

    func autoRead(enable: Bool) {
        Task {
            try await csClientAdapter.autoRead(enable: enable)
        }
    }
}
