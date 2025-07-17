import Foundation
import KMPNativeCoroutinesAsync
import shared

class CsHistoryAdapter {
    private let appService: ChatHistoryAppService

    init(appService: ChatHistoryAppService) {
        self.appService = appService
    }

    func getHistories(page: Int, pageSize: Int) async throws -> CustomerServiceDTO.ChatHistories {
        try await asyncFunction(for: appService.getHistories(page: Int32(page), pageSize: Int32(pageSize)))
    }

    func getHistory(roomId: RoomId) async throws -> [CustomerServiceDTO.ChatMessage] {
        try await asyncFunction(for: appService.getHistory(roomId: roomId))
    }

    func deletes(chatHistories: [CustomerServiceDTO.ChatHistoriesHistory], isExclude: Bool) async throws {
        try await asyncFunction(for: appService.deletes(chatHistories: chatHistories, isExclude: isExclude))
    }
}
