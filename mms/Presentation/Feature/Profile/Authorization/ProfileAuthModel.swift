import Factory
import Foundation

@Observable
class ProfileAuthModel: EventPublisher<ProfileAuthModel.Event> {
    private static let profileValidateFailCountKey: String = "ProfileValidateFailCount"
    private static let maxRetryCount: Int = 5
    enum Event { case verified, wrongPassword, logout }

    @ObservationIgnored @Injected(\.profileAdapter) private var profileAdapter
    @ObservationIgnored @Injected(\.scopedUserDefaults) private var scopedUserDefaults

    func verify(password: String) {
        Task {
            do {
                let result = try await profileAdapter.securityVerify(password: password)

                if result {
                    publisher = .event(.verified)
                    scopedUserDefaults.setValue(0, forKey: ProfileAuthModel.profileValidateFailCountKey)
                } else {
                    let count = scopedUserDefaults.integer(forKey: ProfileAuthModel.profileValidateFailCountKey) + 1
                    scopedUserDefaults.setValue(count, forKey: ProfileAuthModel.profileValidateFailCountKey)
                    if count > 5 {
                        publisher = .event(.logout)
                    } else {
                        publisher = .event(.wrongPassword)
                    }
                }
            } catch {
                publisher = .error(error)
            }
        }
    }
}
