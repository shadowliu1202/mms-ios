import Combine
import Factory
import shared
import SwiftUI

extension View {
    func registerCasinoSettledBetScreen() -> some View {
        navigationDestination(for: CasinoSettledBetScreen.Destination.self) { params in
            CasinoSettledBetScreen(date: params.date)
        }
    }
}

extension Navigator {
    func navigateToCasinoSettledBetScreen(date: Date) {
        append(CasinoSettledBetScreen.Destination(date: date))
    }
}

struct CasinoSettledBetScreen: View {
    @Environment(\.brandDateFormatter) var formatter
    let date: Date
    let model: CasinoSettledModel
    init(date: Date) {
        self.date = date
        model = .init(settledDate: date)
    }

    @Environment(\.navigator) var navigator
    struct Destination: Hashable {
        let date: Date
    }

    var body: some View {
        VStack {
            Spacer()
            CasinoSettledBetScreenView(betRecords: model.betRecords) { bet in
                navigator.navigateToCasinoBetDetailScreen(betId: bet.betId)
            }
            Spacer()
        }
        .topBar(
            title: "\(formatter.format(date, using: .date))",
            titleAlignment: .center,
            leadingView: {
                Button { navigator.popBack() } label: { Image(.arrowLeft) }
            }
        )
    }
}

struct ExpandableBet: Hashable, Identifiable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(summary)
        hasher.combine(records.state.data)
    }

    static func == (lhs: ExpandableBet, rhs: ExpandableBet) -> Bool {
        lhs.summary == rhs.summary && lhs.records.state.data == rhs.records.state.data
    }

    let summary: PeriodSummary
    let records: PagingSource<RecordItem>

    var id: String { "\(summary.hash())" }
}

struct RecordItem: Identifiable, Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(record)
    }

    var id: String { record.identity }
    var record: shared.Record
}

private struct CasinoSettledBetScreenView: View {
    let betRecords: [ExpandableBet]
    let onSelectBet: (shared.Record) -> Void
    var body: some View {
        ScrollView {
            VStack {
                ForEach(betRecords) { bet in
                    ExpandableView(
                        item: {
                            SettledBetView(summary: bet.summary)
                        },
                        content: {
                            BetItems(
                                pagingState: bet.records.state,
                                onSelectBet: onSelectBet,
                                onLoadMore: { bet.records.loadNextPage() },
                            )
                        }
                    )
                }
            }
        }
    }
}

private struct SettledBetView: View {
    @Environment(\.brandDateFormatter) var formatter
    let summary: PeriodSummary
    var body: some View {
        HStack(alignment: .center, spacing: 11) {
            Text(summary.lobbyType.lobbyName())
                .font(
                    Font.custom("PingFang SC", size: 14)
                        .weight(.semibold)
                )
                .foregroundColor(.white)
            Text(
                "( \(formatter.format(summary.startDate, using: .hourMinute)) ~\(formatter.format(summary.endDate, using: .hourMinute)) ) "
            )
            .font(Font.custom("PingFang SC", size: 14))
            .foregroundColor(.textSecondary)
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    SettledBetView(summary: .init(
        lobbyType: .platinum,
        startDate: Date().toInstant(),
        endDate: Date().addingTimeInterval(60 * 60).toInstant()
    ))
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}

private struct BetItems: View {
    let pagingState: PagingState<RecordItem>
    let onSelectBet: (shared.Record) -> Void
    let onLoadMore: () -> Void

    var body: some View {
        PagingLazyVStack(pagingState: pagingState, onLoadMore: onLoadMore) { item in
            BetItemView(record: item.record, onSelect: onSelectBet)
        }
    }
}

extension shared.Record: @retroactive Identifiable {
    public var id: String { betId }
}

private struct BetItemView: View {
    let record: shared.Record
    let onSelect: (shared.Record) -> Void
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 10) {
                // 16/Medium
                Text("\(record.gameName)")
                    .font(
                        Font.custom("PingFang SC", size: 16)
                            .weight(.medium)
                    )
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                // 14/Regular
                Text("\(record.betId)")
                    .font(Font.custom("PingFang SC", size: 14))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                // 12/Semibold
                Text("投注额  \(record.stakes.amount())   预扣 \(record.preDeduct.amount())")
                    .font(
                        Font.custom("PingFang SC", size: 12)
                            .weight(.semibold)
                    )
                    .foregroundColor(Color(red: 0.61, green: 0.61, blue: 0.61))
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                // 12/Semibold
                Text("赢 \(record.winLose.amount)")
                    .font(
                        Font.custom("PingFang SC", size: 12)
                            .weight(.semibold)
                    )
                    .foregroundColor(Color(red: 0.61, green: 0.61, blue: 0.61))
            }
            if record.hasDetails {
                Image("ChevronRight")
            }
        }
        .padding(.leading, 30)
        .padding(.trailing, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .center)
        .background(.greyScaleSidebar)
        .onTapGesture {
            if record.hasDetails {
                onSelect(record)
            }
        }
    }
}

#Preview {
    BetItemView(
        record: .init(
            identity: "test",
            gameName: "name",
            preDeduct: .zero,
            betId: "id",
            winLose: .init(_amount: AccountCurrency.zero),
            hasDetails: true,
            stakes: .zero
        ),
        onSelect: { _ in }
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
