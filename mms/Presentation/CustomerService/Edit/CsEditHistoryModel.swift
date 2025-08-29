import Combine
import Factory
import Foundation
import shared

enum CsHistorySelectionStrategy {
    case include, exclude
}

@Observable
class CsEditHistoryModel: EventPublisher<CsEditHistoryModel.Event> {
    enum Event { case deleted }

    @ObservationIgnored @Injected(\.csHistoryAdapter) private var csHistoryAdapter
    @ObservationIgnored lazy var chatHistorySource: PagingSource<CustomerServiceDTO.ChatHistoriesHistory> = PagingSource(initialKey: 1) { nextPage in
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

    func delete(_ stretagy: CsHistorySelectionStrategy, by items: [CustomerServiceDTO.ChatHistoriesHistory]) {
        Task {
            do {
                try await csHistoryAdapter.deletes(chatHistories: items, isExclude: stretagy == .exclude)
                publisher = .event(.deleted)
            } catch {
                publisher = .error(error)
            }
        }
    }
}
