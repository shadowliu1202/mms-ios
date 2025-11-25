import Foundation
import shared
import Factory

@Observable
class ProfileModel: EventPublisher<ProfileModel.Event> {
    enum Event {}
    @ObservationIgnored @Injected(\.profileAdapter) private var profileAdapter
    
    var memberDetails: MemberDetails?
    
    func initialize() async {
        do {
            memberDetails = try await profileAdapter.getMemberDetails()
        } catch {
            publisher = .error(error)
        }
    }
}
