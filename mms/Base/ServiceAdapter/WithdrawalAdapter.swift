import Foundation
import KMPNativeCoroutinesAsync
import shared

final class WithdrawalAdapter {
    private let appService: WithdrawalAppService

    init(brandModule: BrandModule) {
        appService = brandModule.withdrawal()
    }

    func getLobbyData() async throws -> WithdrawalDto.Lobby {
        try await asyncFunction(for: appService.getLobbyData())
    }
    
    func addBankCard(account: BankAccount) async throws {
        try await asyncFunction(for: appService.addBankCard(account: account))
    }
}
