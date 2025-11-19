import SwiftUI

struct EnterKyc {
    typealias Action = (Bool) -> Void
    let action: Action
    func callAsFunction(_ isMerchantKycQualified: Bool) {
        action(isMerchantKycQualified)
    }
}

struct EnterKycKey: EnvironmentKey {
    static var defaultValue: EnterKyc = .init { _ in}
}

extension EnvironmentValues {
    var enterKyc: EnterKyc {
        get { self[EnterKycKey.self] }
        set { self[EnterKycKey.self] = newValue }
    }
}

extension View {
    func onEnterKyc(_ action: @escaping EnterKyc.Action) -> some View {
        environment(\.enterKyc, .init(action: action))
    }
}
