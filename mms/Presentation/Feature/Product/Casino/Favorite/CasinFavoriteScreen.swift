import shared
import SwiftUI

extension View {
    func registerCasinoFavoriteScreen() -> some View {
        navigationDestination(for: CasinFavoriteScreen.Destination.self) { _ in
            CasinFavoriteScreen()
        }
    }
}

extension Navigator {
    func navigateToCasinoFavorite() {
        append(CasinFavoriteScreen.Destination())
    }
}

private struct CasinFavoriteScreen: View {
    struct Destination: Hashable {}
    @Environment(\.navigator) var navigator
    let model: CasinoGameModel = .init()
    var body: some View {
        CasinFavoriteContent(games: model.favoriteGames, onToogleFavorite: model.toogleFavorite)
            .topBar(
                title: "product_favorite",
                titleAlignment: .center,
                leadingView: { Button(action: navigator.popToRoot) { Image(.arrowLeft) }}
            )
    }
}

private struct CasinFavoriteContent: View {
    let games: [Game]
    let onToogleFavorite: (Game) -> Void
    var body: some View {
        ScrollView {
            GamesView(games: games, onToogleFavorite: onToogleFavorite)
        }
        .frame(maxWidth: .infinity)
    }
}
