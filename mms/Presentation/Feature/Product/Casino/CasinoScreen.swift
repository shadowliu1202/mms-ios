import shared
import SwiftUI

private extension View {
    func registerCasinoGraph() -> some View {
        registerCasinoFavoriteScreen()
            .registerCasinoLobbyScreen()
            .registerCasinoSearchScreen()
            .registerCasinoMyBetScreen()
            .registerCasinoSettledBetScreen()
            .registerCasinoBetDetailScreen()
    }
}

struct CasinoScreen: View {
    let isDrawerOpen: Binding<Bool>
    @State var model: CasinoMainModel = .init()
    let gameModel: CasinoGameModel = .init()
    @Environment(\.navigator) var navigator
    @Environment(\.backToHome) var backToHome

    var body: some View {
        CasinoScreenContent(
            lobbies: model.lobbies,
            customtags: model.tags,
            games: model.games,
            onSelectAllTag: { model.udpateAllTag() },
            onSelectCustomTags: { model.udpateTags($0) },
            onToggleFavorite: gameModel.toogleFavorite,
            onSelectLobby: { type in navigator.navigateToCasinoLobby(lobbyType: type) }
        )
        .task {
            await model.initialize()
        }
        .menuTopBar(
            onTapLogo: { backToHome() },
            isDrawerOpen: isDrawerOpen
        ) {
            HStack(spacing: 15) {
                Button(action: navigator.navigateToCasinoMyBetScreen) {
                    Image("product_record")
                }
                Button(action: navigator.navigateToCasinoFavorite) {
                    Image("product_favorite")
                }
                Button(action: navigator.navigateToCasinoSearch) {
                    Image("product_search")
                }
            }
        }
        .registerCasinoGraph()
    }
}

private struct CasinoScreenContent: View {
    private let MaxLobbyColumn = 3
    let lobbies: [Lobby]
    let customtags: [GameTag.Custom]
    let games: [Game]
    let onSelectAllTag: () -> Void
    let onSelectCustomTags: ([GameTag.Custom]) -> Void
    let onToggleFavorite: (Game) -> Void
    let onSelectLobby: (LobbyType) -> Void
    @State private var selectedTags: Set<TagItem> = [.all]
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack {
                Spacer().height(8)
                Text("common_casino")
                    .font(Font.custom("PingFang SC", size: 24).weight(.semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                Spacer().height(30)
                lobbyView()
                Spacer().height(24)
                TagsView(tags: [.all] + customtags.map { .custom($0) }, selectTags: selectedTags) { tags in
                    selectedTags = Set(tags)
                }
                Spacer().height(24)
                GamesView(games: games, onToogleFavorite: onToggleFavorite)
                Spacer()
            }
        }
        .onChange(of: selectedTags, initial: true) { _, newSelection in
            print("Test \(newSelection)")
            if newSelection.contains(.all) {
                onSelectAllTag()
            } else {
                onSelectCustomTags(newSelection.mapToCustomTags())
            }
        }
        .padding(.horizontal, 24)
    }
}

#Preview {
    let lobbies: [Lobby] = [.init(name: "platinum", type: .platinum, gameCount: 10, isMaintenance: false)]
    let game = CasinoGame(
        identity: "identity",
        name: "name",
        isFavorite: true,
        thumbnail: nil,
        gameStatus: .active,
        requireNoBonusLock: true
    )
    let game2 = CasinoGame(
        identity: "identity2",
        name: "name",
        isFavorite: true,
        thumbnail: nil,
        gameStatus: .active,
        requireNoBonusLock: true
    )
    let game3 = CasinoGame(
        identity: "identity3",
        name: "name",
        isFavorite: true,
        thumbnail: nil,
        gameStatus: .active,
        requireNoBonusLock: true
    )
    let game4 = CasinoGame(
        identity: "identity3",
        name: "name",
        isFavorite: true,
        thumbnail: nil,
        gameStatus: .active,
        requireNoBonusLock: true
    )
    let games = [game, game2, game3, game4]
    CasinoScreenContent(
        lobbies: lobbies,
        customtags: [],
        games: games,
        onSelectAllTag: {},
        onSelectCustomTags: { _ in },
        onToggleFavorite: { _ in },
        onSelectLobby: { _ in }
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}

private extension CasinoScreenContent {
    @ViewBuilder
    private func lobbyView() -> some View {
        Grid(horizontalSpacing: 18) {
            GridRow(alignment: .top) {
                ForEach(lobbies, id: \.self) { lobby in
                    LobbyItem(lobby: lobby, onSelect: onSelectLobby)
                }
                ForEach(0 ..< MaxLobbyColumn - lobbies.count, id: \.self) { _ in
                    Spacer().height(0)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

private struct LobbyItem: View {
    let lobby: Lobby
    let onSelect: (LobbyType) -> Void
    var body: some View {
        VStack {
            ZStack(alignment: .center) {
                Button(action: { onSelect(lobby.type) }) {
                    Image(lobbyImage())
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .foregroundColor(.white)
                }
            }
            Spacer().height(4)
            Text(lobby.name)
        }
    }

    func lobbyImage() -> ImageResource {
        switch lobby.type {
        case .platinum:
            .lobbyPlatinum
        case .emerald:
            .lobbyEmerald
        case .virtual:
            .lobbyVirtual
        }
    }
}
