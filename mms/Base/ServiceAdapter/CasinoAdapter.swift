import Combine
import Foundation
import KMPNativeCoroutinesAsync
import KMPNativeCoroutinesCombine
import shared

class CasinoAdapter {
    private let appService: CasinoAppService

    init(appService: CasinoAppService) {
        self.appService = appService
    }

    func getLobbies() async throws -> [Lobby] {
        return try await asyncFunction(for: appService.getLobbies())
    }

    func getTags() async throws -> [GameTag.Custom] {
        return try await asyncFunction(for: appService.getTags()).customTags
    }

    func observeGames(lobbyType: LobbyType) -> AnyPublisher<[CasinoGame], any Error> {
        return createPublisher(for: appService.observeGames(lobbyType: lobbyType))
    }

    func observeGames(tags: [GameTag.Custom]) -> AnyPublisher<[CasinoGame], any Error> {
        return createPublisher(for: appService.observeGames(tags: tags.map { tag in CasinoDTO.TagId(id: tag.id) }))
    }

    func toogleFavorite(game: Game) async throws {
        try await asyncFunction(for: appService.toggleFavorite(gameId: game.identity))
    }

    func observeFavoriteGames() -> AnyPublisher<[CasinoGame], any Error> {
        return createPublisher(for: appService.observeFavoriteGames())
    }

    func getKeywordsSuggestions() async throws -> [GameKeyword] {
        return try await asyncFunction(for: appService.getKeywordsSuggestions())
    }

    func searchGames(keywords: GameKeyword) -> AnyPublisher<[CasinoGame], any Error> {
        return createPublisher(for: appService.searchGame(keyword: keywords))
    }

    func getMyBetSummary() async throws -> BetSummary {
        return try await asyncFunction(for: appService.getBetSummary())
    }

    func getPeriodSummary(date: Date) async throws -> [PeriodSummary] {
        return try await asyncFunction(for: appService.getPeriodSummary(date: date.toInstant()))
    }

    func getRecord(lobbyType: LobbyType, beginDate: KInstant, endDate: KInstant, itemOffset: Int, itemCount: Int) async throws -> PageData<shared.Record> {
        let result = try await asyncFunction(for: appService.getRecords(lobbyType: lobbyType, beginDate: beginDate, endDate: endDate, itemOffset: Int32(itemOffset), itemCount: Int32(itemCount)))
        return PageData(data: result.data, total: Int(result.total))
    }
}
