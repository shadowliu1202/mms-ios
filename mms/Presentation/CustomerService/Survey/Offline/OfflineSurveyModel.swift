import Foundation
import shared
import Factory

@Observable
class OfflineSurveyModel: EventPublisher<OfflineSurveyModel.Event> {
    enum Event {
        case submitSuccess
    }
    enum EmailVerification {
        case errorFormat, isEmpty, valid
    }
    
    @ObservationIgnored @Injected(\.loginStateAdapter) private var loginStateAdapter
    @ObservationIgnored @Injected(\.csClientAdapter) private var csClientAdapter
    
    var isLogin: Bool = false
    var email: String?
    var emailVerification: EmailVerification? {
        guard let email else { return nil }
        
        return if email.isEmpty {
            .isEmpty
        } else if !Account.Email(email: email).isValid() {
            .errorFormat
        } else {
            .valid
        }
    }
    var message: String?
    
    var isSubmitEnabled: Bool {
        (isLogin || emailVerification == .valid) && message?.isEmpty == false
    }
    
    func initialize() async throws {
        isLogin = try await loginStateAdapter.isLogin().firstOrThrow()
    }
    
    func submit() {
        Task {
            do {
                try await csClientAdapter.postOfflineMessage(string: message!, email: email!)
                publisher = .event(.submitSuccess)
            }catch {
                publisher = .error(error)
            }
        }
    }
}
