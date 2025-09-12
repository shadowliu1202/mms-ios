import Combine
import Factory
import Foundation
import shared

@Observable
class PreSurveyModel {
    @ObservationIgnored @Injected(\.csClientAdapter) private var csClientAdapter
    
    var preSurvey: CustomerServiceDTO.CSSurvey? = nil


    func getPreSurvey() {
        Task {
            preSurvey = try await csClientAdapter.getPreChatSurvey()
        }
    }
}
