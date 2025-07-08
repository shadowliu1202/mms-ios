import shared
import SwiftUI

extension View {
    func exitSurveyDestination() -> some View {
        navigationDestination(for: ExitSurveyScreen.Destination.self) { destination in
            ExitSurveyScreen(roomId: destination.roomId)
        }
    }
}

struct ExitSurveyScreen: View {
    struct Destination: Hashable {
        let roomId: RoomId
    }

    @Environment(\.navigator) var navigator
    @Environment(\.closeCs) var closeCs
    @Environment(\.handleError) var handleError
    
    @State var exitSurveyModel = ExitSurveyModel()
    
    let roomId: RoomId

    var body: some View {
        SurveyView(
            survey: exitSurveyModel.exitSurvey,
            onSubmit: { exitSurveyModel.answerExitSurvey(for: roomId, by: $0) },
            onSkip: { closeCs() },
            onCloseCs: { closeCs() }
        )
        .task { exitSurveyModel.getExitSurvey() }
        .onConsume(exitSurveyModel, handleError) { event in
            switch event {
            case .exitCs:
                closeCs()
            }
        }
    }
}
