import Factory
import Foundation
import shared

@Observable
class DepositHistoryModel: EventPublisher<DepositHistoryModel.Event> {
    enum Event {}

    static let allStatuses: [PaymentStatus] = [.succeeded, .failed, .processing, .documentRequired]

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.depositAdapter) private var depositAdapter
    @ObservationIgnored private lazy var logSource: PagingSource<DepositDto.Log> = PagingSource(initialKey: 1) { [unowned self] nextPage in
        do {
            let result = if statuses.isEmpty {
                [DepositDto.Log]()
            } else {
                try await depositAdapter.getHistory(start: startDate, end: endDate, statuses: statuses, page: nextPage)
            }
            return .success(
                .init(
                    data: result,
                    totalCount: 0,
                    hasMore: result.isEmpty == false
                )
            )
        } catch {
            return .failure(error)
        }
    }

    override init() {
        @Injected(\.calendar) var calendar
        filterType = .last7Days
        startDate = FilterDatePickerType.last7Days.startDefault(by: calendar)
        endDate = FilterDatePickerType.last7Days.endDefault(by: calendar)
    }
    
    private var amountTask: Task<Void, Never>? = nil
    private var logTask: Task<Void, Never>? = nil

    var pagingState: PagingState<DepositDto.Log> { logSource.state }

    private(set) var totalAmount: CurrencyUnit? = nil

    var filterType: FilterDatePickerType = .last7Days
    var startDate: Date = .init()
    var endDate: Date = .init()
    var statuses: [PaymentStatus] = allStatuses

    func loadAmount() {
        amountTask?.cancel()
        amountTask = asyncScheduler.create { [unowned self] in
            totalAmount = nil
            do {
                try await Task.sleep(for: .milliseconds(800))
                totalAmount = try await depositAdapter.getTotalSuccessAmount(start: startDate, end: endDate)
            } catch {
                if !(error is CancellationError) {
                    publisher = .error(error)
                }
            }
        } as? Task<Void, Never>
    }

    func reset() {
        logTask?.cancel()
        logTask = asyncScheduler.create { [unowned self] in
            do {
                try await Task.sleep(for: .milliseconds(800))
                logSource.reset()
            } catch {}
        } as? Task<Void, Never>
    }
    
    func loadMore() {
        logSource.loadNextPage()
    }
}
