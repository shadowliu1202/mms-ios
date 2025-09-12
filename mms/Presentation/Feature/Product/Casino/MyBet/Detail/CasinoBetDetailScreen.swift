import Combine
import Factory
import shared
import SwiftUI

extension View {
    func registerCasinoBetDetailScreen() -> some View {
        navigationDestination(for: CasinoBetDetailScreen.Destination.self) { params in
            CasinoBetDetailScreen(betId: params.betId)
        }
    }
}

extension Navigator {
    func navigateToCasinoBetDetailScreen(betId: String) {
        append(CasinoBetDetailScreen.Destination(betId: betId))
    }
}

struct CasinoBetDetailScreen: View {
    struct Destination: Hashable {
        let betId: String
    }

    let betId: String
    var body: some View {
        Text("CasinoBetDetailScreen")
    }
}
