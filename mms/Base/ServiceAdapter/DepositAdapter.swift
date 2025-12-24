import Foundation
import KMPNativeCoroutinesAsync
import shared

final class DepositAdapter {
    private let appService: DepositAppService

    init(brandModule: BrandModule) {
        appService = brandModule.deposit()
    }

    func getLobbyData() async throws -> DepositDto.Lobby {
        try await asyncFunction(for: appService.getLobbyData())
    }

    func requestDeposit(method: DepositMethod, amount: CurrencyUnit) async throws -> PaymentInfo {
        try await asyncFunction(for: appService.requestDeposit(method: method, amount: amount))
    }

    func getLogDetail(displayId: String) async throws -> DepositDto.LogDetail {
        try await asyncFunction(for: appService.getLogDetail(displayId: displayId))
    }

    func getTotalSuccessAmount(start: Date, end: Date) async throws -> CurrencyUnit {
        try await asyncFunction(for: appService.getTotalSuccessAmount(start: start.toInstant(), end: end.toInstant()))
    }

    func getHistory(start: Date, end: Date, statuses: [PaymentStatus], page: Int) async throws -> [DepositDto.Log] {
        try await asyncFunction(for: appService.getHistory(
            start: start.toInstant(),
            end: end.toInstant(),
            statuses: statuses,
            page: Int32(page)
        ))
    }
}
