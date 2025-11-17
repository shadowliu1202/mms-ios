import SwiftUI

struct EnterProfile {
    typealias Action = (EnterProfile.Config?) -> Void
    let action: Action
    func callAsFunction(_ config: EnterProfile.Config = .init()) {
        action(config)
    }
    
    struct Config {
        var animation: Bool = true
        var enterSubpage: ProfileSubpage? = nil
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
