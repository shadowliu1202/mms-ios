import Combine
import Factory
import Foundation
import KMPNativeCoroutinesAsync
import shared

@Observable
class WaitingModel: EventPublisher<WaitingModel.Event> {
    enum Event {
        case csOccupied
    }

    @ObservationIgnored @Injected(\.asyncImageCookieManager) private var asyncImageCookieManager
    @ObservationIgnored @Injected(\.csClientAdapter) private var csClientAdapter

    private(set) var isProcessing: Bool = false
    private(set) var status: Connection.Status? = nil

    private var cancellables = Set<AnyCancellable>()

    override init() {
        super.init()
        csClientAdapter
            .connection
            .assertNoFailure()
            .sink { self.status = $0 }
            .store(in: &cancellables)
    }

    func initialize(by answers: CustomerServiceDTO.CSSurveyAnswers?) async {
        do {
            let connection = try await csClientAdapter.checkConnection()

            switch onEnum(of: connection) {
            case .notExist:
                try await csClientAdapter.connectWith(answers: answers)
            default:
                break
            }

            try await asyncImageCookieManager.syncCookies()
        } catch {
            publisher = .event(.csOccupied)
        }
    }

    func stop() {
        Task {
            isProcessing = true
            do {
                _ = try await csClientAdapter.close()
                publisher = .event(.csOccupied)
            } catch {
                publisher = .error(error)
            }
            isProcessing = false
        }
    }
}
