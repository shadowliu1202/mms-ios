import SwiftUICore

extension View {
    func registerOtpLoginDestination() -> some View {
        navigationDestination(for: OtpLoginScreen.Destination.self) { _ in
            OtpLoginScreen()
        }
    }
}

struct OtpLoginScreen: View {
    struct Destination: Hashable {}
    var body: some View {
        Text("OtpScreen")
    }
}
