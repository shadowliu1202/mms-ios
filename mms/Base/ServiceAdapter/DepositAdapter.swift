import Foundation
import KMPNativeCoroutinesAsync
import shared

final class DepositAdapter {
    private let appService: DepositAppService

    init(brandModule: BrandModule) {
        appService = brandModule.deposit()
    }
    
    func getLobbyData() async throws -> DepositLobby {
        try await asyncFunction(for: appService.getLobbyData())
    }
    
    func requestDeposit(method:DepositMethod, amount:CurrencyUnit ) async throws -> PaymentInfo {
        try await asyncFunction(for: appService.requestDeposit(method: method, amount: amount))
    }
}
