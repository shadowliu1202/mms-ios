import shared
import SwiftUI

struct GamesView: View {
    let MaxGameColumn: Int = 3
    let games: [Game]
    let onToogleFavorite: (Game) -> Void

    var body: some View {
        let grouped = games.chunked(into: 3)
        Grid(horizontalSpacing: 14, verticalSpacing: 8) {
            ForEach(grouped, id: \.first?.identity) { row in
                GridRow(alignment: .top) {
                    ForEach(row, id: \.identity) { game in
                        GameItem(item: game, onToogleFavorite: onToogleFavorite)
                    }
                    ForEach(0 ..< MaxGameColumn - row.count, id: \.self) { _ in
                        Spacer().height(0)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

struct GameItem: View {
    let item: Game
    let onToogleFavorite: (Game) -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ZStack(alignment: .bottomTrailing) {
                Rectangle()
                    .foregroundColor(.clear)
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .aspectRatio(contentMode: .fit)
                    .background(
                        LinearGradient(
                            stops: [
                                Gradient.Stop(color: .black.opacity(0), location: 0.00),
                                Gradient.Stop(color: .black.opacity(0.6), location: 1.00),
                            ],
                            startPoint: UnitPoint(x: 0.5, y: 0.83),
                            endPoint: UnitPoint(x: 0.5, y: 1)
                        )
                    )
                    .background(
                        AsyncImage(
                            url: .init(string: item.thumbnail?.path() ?? ""),
                            content: { image in image.resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity)
                                .clipped()
                            },
                            placeholder: { Image("DefaultGameIcon").resizable() }
                        )
                    )
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .inset(by: 0.5)
                            .stroke(Color(red: 0.78, green: 0.83, blue: 0.87), lineWidth: 1)
                    )
                Button(action: { onToogleFavorite(item) }) {
                    favoriteIcon().padding(4)
                }
            }
            Text(item.name)
                .font(Font.custom("PingFang SC", size: 12))
                .foregroundColor(.textPrimary)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    func favoriteIcon() -> some View {
        if item.isFavorite {
            Image("game-favorite-active")
        } else {
            Image("game-favorite-activeinactive")
        }
    }
}

#Preview {
    let game = DefaultGame(defaultIdentity: "identity1", defaultName: "name1")
    let game2 = DefaultGame(defaultIdentity: "identity2", defaultName: "name2")
    ZStack {
        Color.gray
        GamesView(games: [game, game2]) { _ in }
    }
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}

private class DefaultGame: Game {
    var defaultIdentity: String = ""
    var defaultName: String = ""
    init(defaultIdentity: String, defaultName: String) {
        self.defaultIdentity = defaultIdentity
        self.defaultName = defaultName
    }

    override var identity: String { defaultIdentity }
    override var name: String { defaultName }
    override var isFavorite: Bool { true }
    override var thumbnail: HttpImage? { nil }
    override var gameStatus: GameStatus { .active }
    override var requireNoBonusLock: Bool { false }
}
