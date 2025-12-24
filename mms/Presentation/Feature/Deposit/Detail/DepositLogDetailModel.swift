import Factory
import Foundation
import shared

@Observable
class DepositLogDetailModel: EventPublisher<DepositRequestModel.Event> {
    enum Event {}

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.depositAdapter) private var depositAdapter

    var data: DepositDto.LogDetail?

    func initialize(id: String) async {
        do {
            data = try await depositAdapter.getLogDetail(displayId: id)
        } catch {
            publisher = .error(error)
        }
    }
}
