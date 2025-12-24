import Combine
import Factory
import shared
import SwiftUI

extension View {
    func registerCasinoMyBetScreen() -> some View {
        navigationDestination(for: CasinoMyBetScreen.Destination.self) { _ in
            CasinoMyBetScreen()
        }
    }
}

extension Navigator {
    func navigateToCasinoMyBetScreen() {
        append(CasinoMyBetScreen.Destination())
    }
}

struct CasinoMyBetScreen: View {
    let model: CasinoMyBetModel = .init()
    @Environment(\.navigator) var navigator
    @Environment(\.configuration) var config
    @Environment(\.calendar) var calendar
    struct Destination: Hashable {}
    var body: some View {
        MyBetSummaryView(records: model.myBet, onUnSettledBetSelected: {}, onBetSelected: { bet in
            navigator.navigateToCasinoSettledBetScreen(date: bet.createdDateTime.atStartOf(using: calendar))
        })
        .topBar(
            title: "product_my_bet",
            titleAlignment: .center,
            leadingView: { Button { navigator.popBack() } label: { Image(.arrowLeft) }}
        )
    }
}

struct MyBetSummaryView: View {
    let records: BetSummary?
    let onUnSettledBetSelected: () -> Void
    let onBetSelected: (BetSummary.DateSummary) -> Void
    var body: some View {
        if let records {
            if records.summary.isEmpty, records.incompleteBetCount == 0 {
                emptyResult()
            } else {
                ScrollView {
                    VStack {
                        Spacer().height(32)
                        Divider().overlay(.greyScaleDivider)
                        ForEach(Array(records.summary.enumerated()), id: \.offset) { index, summary in
                            MyBetView(bet: summary, onTaped: onBetSelected)
                            if index < records.summary.count - 1 { Divider().overlay(.greyScaleDivider) }
                        }
                        Divider().overlay(.greyScaleDivider)
                        Spacer()
                    }
                }
            }
        } else {
            VStack {
                Text("Loading")
                Spacer()
            }
        }
    }

    func emptyResult() -> some View {
        VStack {
            Image("icon_empty_result")
            Text("No result")
        }
    }
}

struct MyBetView: View {
    let bet: BetSummary.DateSummary
    let onTaped: (BetSummary.DateSummary) -> Void
    var body: some View {
        Button {
            onTaped(bet)
        } label: {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .center) {
                        Text(bet.createdDateTime.description())
                            .font(
                                Font.custom("PingFang SC", size: 16)
                                    .weight(.medium)
                            )
                            .foregroundColor(.white)
                        Text("\(bet.count)条纪录")
                            .font(Font.custom("PingFang SC", size: 14))
                            .foregroundColor(Color(red: 0.35, green: 0.35, blue: 0.35))
                    }
                    HStack(alignment: .center) {
                        Text("总投注额 \(bet.totalStakes.formatString())    ")
                            .font(
                                Font.custom("PingFang SC", size: 14)
                                    .weight(.medium)
                            )
                            .foregroundColor(Color(red: 0.61, green: 0.61, blue: 0.61))
                        Text("赢 \(bet.totalResult.amount.formatString())")
                            .font(
                                Font.custom("PingFang SC", size: 14)
                                    .weight(.medium)
                            )
                            .foregroundColor(Color(red: 0.61, green: 0.61, blue: 0.61))
                    }
                }
                Spacer()
                Image("ChevronRight")
            }
            .padding(.leading, 30)
            .padding(.trailing, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    MyBetView(
        bet: .init(totalStakes: .zero, totalResult: .init(_amount: AccountCurrency.zero), createdDateTime: .init(
            year: 2024,
            month: .april,
            dayOfMonth: 2
        ), count: 1),
        onTaped: { _ in }
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
