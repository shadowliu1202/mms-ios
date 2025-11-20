import Factory
import Foundation
import shared

@Observable
class IdentityVerificationModel: EventPublisher<IdentityVerificationModel.Event> {
    enum Event {
        case success
    }

    @ObservationIgnored @Injected(\.profileAdapter) private var profileAdapter

    func submit(frontIdentity: Data, backIdentity: Data?, selfie: Data) {
        Task {
            let cardBackSource: FileSource? = if let backIdentity { .init(data: backIdentity) } else { nil }
            try await profileAdapter.submitKyc(
                cardFrontSource: .init(data: frontIdentity),
                cardBackSource: cardBackSource,
                selfieSource: .init(data: selfie)
            )
            publisher = .event(.success)
        }
    }
}
