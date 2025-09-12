import Combine
import Factory
import Foundation
import shared
import SwiftUI

@Observable
class CasinoGameModel {
    @ObservationIgnored @Injected(\.casinoAdapter) private var casinoAdapter
    var favoriteGames: [Game] = []
    private var cancellables = Set<AnyCancellable>()

    init() {
        casinoAdapter.observeFavoriteGames()
            .assertNoFailure()
            .sink { [unowned self] in
                favoriteGames = $0
            }
            .store(in: &cancellables)
    }

    func toogleFavorite(game: Game) {
        Task {
            try await casinoAdapter.toogleFavorite(game: game)
        }
    }
}
