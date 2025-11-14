import SwiftUI

struct EnterProfile {
    typealias Action = (ProfileSubpage?) -> Void
    let action: Action
    func callAsFunction(_ subpage: ProfileSubpage? = nil) {
        action(subpage)
    }
}

struct EnterProfileKey: EnvironmentKey {
    static var defaultValue: EnterProfile = .init { _ in}
}

extension EnvironmentValues {
    var enterProfile: EnterProfile {
        get { self[EnterProfileKey.self] }
        set { self[EnterProfileKey.self] = newValue }
    }
}

extension View {
    func onEnterProfile(_ action: @escaping EnterProfile.Action) -> some View {
        environment(\.enterProfile, .init(action: action))
    }
}

enum ProfileSubpage{
    case kyc
}
