import Combine
import Factory
import Foundation
import shared

@Observable
class CsMainModel {
    static let pageSize: Int = 20

    @ObservationIgnored @Injected(\.csClientAdapter) private var csClient
    @ObservationIgnored @Injected(\.csHistoryAdapter) private var csHistoryAdapter
    @ObservationIgnored lazy var chatHistorySource: PagingSource<CustomerServiceDTO.ChatHistoriesHistory> = createSource()

    private(set) var isInChat = false

    private var cancellables = Set<AnyCancellable>()

    init() {
        csClient.connection.assertNoFailure()
            .sink { self.isInChat = $0.isInChat }
            .store(in: &cancellables)
    }

    private func createSource() -> PagingSource<CustomerServiceDTO.ChatHistoriesHistory> {
        PagingSource(initialKey: 1) { nextPage in
            do {
                let result = try await self.csHistoryAdapter.getHistories(page: nextPage, pageSize: CsMainModel.pageSize)
                return .success(.init(
                    data: result.histories,
                    totalCount: Int(result.totalCount),
                    hasMore: result.histories.isEmpty == false
                ))
            } catch {
                return .failure(error)
            }
        }
    }
}

private extension Connection.Status {
    var isInChat: Bool {
        if case .notExist = onEnum(of: self) { return false }
        return true
    }
}
