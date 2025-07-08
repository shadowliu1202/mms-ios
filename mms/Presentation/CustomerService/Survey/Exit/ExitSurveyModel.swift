import Combine
import Factory
import Foundation
import shared

@Observable
class ExitSurveyModel: EventPublisher<ExitSurveyModel.Event> {
    enum Event {
        case exitCs
    }

    @ObservationIgnored @Injected(\.csClientAdapter) private var csClientAdapter

    var exitSurvey: CustomerServiceDTO.CSSurvey? = nil

    func getExitSurvey() {
        Task {
            exitSurvey = try await csClientAdapter.getExitSurvey()
        }
    }

    func answerExitSurvey(for roomId: RoomId, by answers: CustomerServiceDTO.CSSurveyAnswers) {
        Task {
            do {
                try await csClientAdapter.answerExitSurvey(roomId: roomId, answers: answers)
                publisher = .event(.exitCs)
            } catch {
                publisher = .error(error)
            }
        }
    }
}
