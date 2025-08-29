import Combine
import Factory
import shared
import SwiftUI

@Observable
class CasinoSettledModel {
    private static let loadItemCount = 20
    @ObservationIgnored @Injected(\.casinoAdapter) private var casinoAdapter
    let settledDate: Date
    var betRecords: [ExpandableBet] = []

    init(settledDate: Date) {
        self.settledDate = settledDate
        Task {
            let myBet = try await casinoAdapter.getPeriodSummary(date: settledDate)
            betRecords = myBet.map { ExpandableBet(summary: $0, records: getBetRecords(betSummary: $0)) }
        }
    }

    private func getBetRecords(betSummary: PeriodSummary) -> PagingSource<RecordItem> {
        return PagingSource(initialKey: 0) { nextPage in
            do {
                let result = try await self.casinoAdapter.getRecord(lobbyType: betSummary.lobbyType, beginDate: betSummary.startDate, endDate: betSummary.endDate, itemOffset: nextPage * CasinoSettledModel.loadItemCount, itemCount: CasinoSettledModel.loadItemCount)
                return .success(.init(
                    data: result.data.map { RecordItem(record: $0) },
                    totalCount: Int(result.total),
                    hasMore: Int(result.data.count) == CasinoSettledModel.loadItemCount
                ))
            } catch {
                return .failure(error)
            }
        }
    }
}
