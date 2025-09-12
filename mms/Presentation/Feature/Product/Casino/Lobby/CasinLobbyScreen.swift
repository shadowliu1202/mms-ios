import Combine
import Factory
import shared
import SwiftUI

extension View {
    func registerCasinoLobbyScreen() -> some View {
        navigationDestination(for: CasinLobbyScreen.Destination.self) { dest in
            CasinLobbyScreen(lobbyType: dest.lobbyType)
        }
    }
}

extension Navigator {
    func navigateToCasinoLobby(lobbyType: LobbyType) {
        append(CasinLobbyScreen.Destination(lobbyType: lobbyType))
    }
}

@Observable
private class CasinoLobbyModel {
    @ObservationIgnored @Injected(\.casinoAdapter) private var casinoAdapter
    @ObservationIgnored private let selectLobby = PassthroughSubject<LobbyType, Never>()
    private var cancellables = Set<AnyCancellable>()
    var games: [Game] = []
    init() {
        selectLobby
            .map { [unowned self] lobby in
                casinoAdapter.observeGames(lobbyType: lobby)
            }
            .switchToLatest()
            .receive(on: DispatchQueue.main)
            .assertNoFailure()
            .sink { [unowned self] result in
                games = result
            }
            .store(in: &cancellables)
    }

    func setLobby(_ lobby: LobbyType) {
        selectLobby.send(lobby)
    }
}

private struct CasinLobbyScreen: View {
    struct Destination: Hashable {
        let lobbyType: LobbyType
    }

    let lobbyType: LobbyType

    @Environment(\.navigator) var navigator
    let model: CasinoLobbyModel = .init()
    let gameModel: CasinoGameModel = .init()

    var body: some View {
        CasinoLobbyContent(games: model.games, onToogleFavorite: gameModel.toogleFavorite)
            .topBar(
                title: lobbyType.lobbyName(),
                titleAlignment: .center,
                leadingView: { Button(action: navigator.popToRoot) { Image(.arrowLeft) }}
            )
            .task {
                model.setLobby(lobbyType)
            }
    }
}

extension LobbyType {
    func lobbyName() -> LocalizedStringKey {
        switch self {
        case .platinum:
            "product_casino_ag"
        case .emerald:
            "product_casino_n2live"
        case .virtual:
            "product_casino_pgsoft"
        }
    }
}

private struct CasinoLobbyContent: View {
    let games: [Game]
    let onToogleFavorite: (Game) -> Void
    var body: some View {
        ScrollView {
            GamesView(games: games, onToogleFavorite: onToogleFavorite)
        }
        .frame(maxWidth: .infinity)
    }
}
