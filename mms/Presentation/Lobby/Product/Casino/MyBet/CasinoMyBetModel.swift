
import Combine
import Factory
import shared
import SwiftUI

@Observable
class CasinoMyBetModel {
    @ObservationIgnored @Injected(\.casinoAdapter) private var casinoAdapter
    var myBet: BetSummary?

    init() {
        Task {
            myBet = try await casinoAdapter.getMyBetSummary()
        }
    }
}
