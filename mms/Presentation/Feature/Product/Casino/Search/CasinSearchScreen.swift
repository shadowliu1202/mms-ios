import Combine
import Factory
import shared
import SwiftUI
import WrappingHStack

extension View {
    func registerCasinoSearchScreen() -> some View {
        navigationDestination(for: CasinSearchScreen.Destination.self) { _ in
            CasinSearchScreen()
        }
    }
}

extension Navigator {
    func navigateToCasinoSearch() {
        append(CasinSearchScreen.Destination())
    }
}

@Observable
private class CasinoSearchModel {
    @ObservationIgnored @Injected(\.casinoAdapter) private var casinoAdapter
    @ObservationIgnored private let searchKeyword = PassthroughSubject<String, Never>()
    private var cancellables = Set<AnyCancellable>()
    var isProcessing = false
    var games: [Game] = []
    var keywordSuggestions: [GameKeyword] = []
    init() {
        searchKeyword
            .filter { GameKeyword(value: $0).verify(isIgnoreNull: true).isEmpty }
            .debounce(for: 0.3, scheduler: RunLoop.main)
            .map { [unowned self] value in
                casinoAdapter.searchGames(keywords: GameKeyword(value: value))
            }
            .switchToLatest()
            .receive(on: DispatchQueue.main)
            .assertNoFailure()
            .sink { [unowned self] result in
                isProcessing = false
                games = result
            }
            .store(in: &cancellables)
        Task {
            try await keywordSuggestions = casinoAdapter.getKeywordsSuggestions()
        }
    }

    func search(_ keyword: String) {
        isProcessing = true
        searchKeyword.send(keyword)
    }
}

private struct CasinSearchScreen: View {
    struct Destination: Hashable {}
    @Environment(\.navigator) var navigator
    let model: CasinoSearchModel = .init()
    let gameModel: CasinoGameModel = .init()
    var body: some View {
        CasinoSearchContent(
            isProcess: model.isProcessing,
            games: model.games,
            searchSuggestion: model.keywordSuggestions,
            onToogleFavorite: gameModel.toogleFavorite,
            onSearchGame: model.search
        )
    }
}

private struct CasinoSearchContent: View {
    let isProcess: Bool
    @State var searchWord: String = ""
    @Environment(\.navigator) var navigator
    let games: [Game]
    let searchSuggestion: [GameKeyword]
    let onToogleFavorite: (Game) -> Void
    let onSearchGame: (String) -> Void
    var body: some View {
        ScrollView {
            if GameKeyword(value: searchWord).verify(isIgnoreNull: true).isEmpty {
                searchResult()
            } else if !searchWord.isEmpty {
                searchHint()
            } else {
                suggestion()
            }
        }
        .safeAreaInset(edge: .top) {
            searchBar()
        }
        .frame(maxWidth: .infinity)
        .onChange(of: searchWord) { _, newValue in
            onSearchGame(newValue)
        }
    }

    @ViewBuilder
    func searchBar() -> some View {
        HStack(alignment: .center) {
            Button { navigator.popBack() } label: { Image("ArrowLeft") }
            Spacer().width(6)
            ZStack(alignment: .trailing) {
                TextField("product_enter_search_keyword", text: $searchWord)
                    .frame(maxHeight: 32)
                    .padding(.leading, 16)
                    .background(.greyScaleBlack)
                if !searchWord.isEmpty {
                    Button(action: {
                        searchWord = ""
                    }) {
                        Image("Close")
                            .foregroundColor(.gray)
                            .padding(.trailing, 8)
                    }
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
                }
            }
        }
        .navigationBarHidden(true)
        .frame(maxWidth: .infinity, maxHeight: 48, alignment: .leading)
        .padding(.leading, 30)
        .padding(.trailing, 16)
        .background(.greyScaleChatWindow)
    }

    @ViewBuilder
    func searchResult() -> some View {
        VStack {
            if isProcess {
                Spacer().height(160)
                ProgressView()
            } else if games.isEmpty {
                Spacer().height(160)
                Image("No Results Found")
                Text("common_no_games_found")
                    .font(Font.custom("PingFang SC", size: 14))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.textPrimary)
            } else {
                Spacer().height(32)
                GamesView(games: games, onToogleFavorite: onToogleFavorite)
                    .padding(.horizontal, 24)
            }
        }
    }

    @ViewBuilder
    func suggestion() -> some View {
        VStack(alignment: .leading) {
            Text("product_top_search")
                .font(Font.custom("PingFang SC", size: 14).weight(.medium))
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer().height(16)
            WrappingHStack(alignment: .leading) {
                ForEach(searchSuggestion, id: \.self) { suggestion in
                    SearchKeyword(keyword: suggestion) { keyword in
                        searchWord = keyword.value
                    }
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
    }

    @ViewBuilder
    func searchHint() -> some View {
        VStack {
            Text("product_search_condition_not_match") // Replace with localized string if needed
                .font(.system(size: 16, weight: .medium)) // Medium text style
                .foregroundColor(.primary) // TextPrimary equivalent
            Spacer()
                .frame(height: 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(.top, 24)
        .padding(.horizontal, 30)
    }
}

struct SearchKeyword: View {
    let keyword: GameKeyword
    let onSelected: (GameKeyword) -> Void

    var body: some View {
        Button {
            onSelected(keyword)
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Text(keyword.value)
                    .font(
                        Font.custom("PingFang SC", size: 12)
                            .weight(.medium)
                    )
                    .multilineTextAlignment(.center)
                    .foregroundColor(.textPrimary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(tagBackground())
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.5), radius: 9, x: 4, y: 4)
        }
    }

    @ViewBuilder
    func tagBackground() -> some View {
        LinearGradient(
            stops: [
                Gradient.Stop(color: .gradientTag, location: 0.00),
                Gradient.Stop(color: .gradientTagEnd, location: 1.00),
            ],
            startPoint: UnitPoint(x: 0.5, y: 0),
            endPoint: UnitPoint(x: 0.5, y: 1)
        )
    }
}

#Preview {
    @Previewable @State var keyword: String = ""
    CasinoSearchContent(
        isProcess: true,
        searchWord: keyword,
        games: [],
        searchSuggestion: [GameKeyword(value: "Test")],
        onToogleFavorite: { _ in },
        onSearchGame: { _ in }
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}

#Preview {
    @Previewable @State var keyword: String = "ke"
    CasinoSearchContent(
        isProcess: true,
        searchWord: keyword,
        games: [],
        searchSuggestion: [GameKeyword(value: "Test")],
        onToogleFavorite: { _ in },
        onSearchGame: { _ in }
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}

#Preview {
    @Previewable @State var keyword: String = "asdfasfa"
    CasinoSearchContent(
        isProcess: true,
        searchWord: keyword,
        games: [],
        searchSuggestion: [GameKeyword(value: "Test")],
        onToogleFavorite: { _ in },
        onSearchGame: { _ in }
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
