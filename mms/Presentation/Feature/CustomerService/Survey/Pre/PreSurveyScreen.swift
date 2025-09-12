import shared
import SwiftUI

extension View {
    func preSurveyDestination() -> some View {
        navigationDestination(for: PreSurveyScreen.Destination.self) { _ in
            PreSurveyScreen()
        }
    }
}

struct PreSurveyScreen: View {
    struct Destination: Hashable {}

    @Environment(\.navigator) var navigator
    @Environment(\.closeCs) var closeCs

    @State var preSurveyModel = PreSurveyModel()
    
    var body: some View {
        SurveyView(
            survey: preSurveyModel.preSurvey,
            onSubmit: { navigator.append(WaitingScreen.Destination(answers: $0)) },
            onSkip: { navigator.append(WaitingScreen.Destination(answers: nil)) },
            onCloseCs: { closeCs() }
        )
        .task { preSurveyModel.getPreSurvey() }
    }
}
