import Combine
import Factory
import shared
import SwiftUI

@Observable
class CasinoMainModel {
    @ObservationIgnored @Injected(\.casinoAdapter) private var casinoAdapter
    @ObservationIgnored private let selectTags = PassthroughSubject<[GameTag.Custom], Never>()
    private var cancellables = Set<AnyCancellable>()
    var lobbies: [Lobby] = []
    var tags: [GameTag.Custom] = []
    var games: [Game] = []
    init() {
        selectTags
            .map { [unowned self] tags in
                casinoAdapter.observeGames(tags: tags)
            }
            .switchToLatest()
            .receive(on: DispatchQueue.main)
            .assertNoFailure()
            .sink { [unowned self] result in
                games = result
            }
            .store(in: &cancellables)
    }

    func test(games: [GameTag.Custom]) -> AnyPublisher<[Int], any Error> {
        Just(games.map { tag in
            Int(tag.id)
        })
        .setFailureType(to: Error.self)
        .eraseToAnyPublisher()
    }

    func initialize() async {
        do {
            lobbies = try await casinoAdapter.getLobbies()
            tags = try await casinoAdapter.getTags()
        } catch {
            print("\(error)")
        }
    }

    func udpateTags(_ tags: [GameTag.Custom]) {
        selectTags.send(tags)
    }

    func udpateAllTag() {
        selectTags.send([])
    }
}
