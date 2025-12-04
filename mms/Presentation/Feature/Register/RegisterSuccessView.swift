import SwiftUI

extension View {
    func registerSuccessDestination() -> some View {
        navigationDestination(for: RegisterSuccessView.Destination.self) { _ in
            RegisterSuccessView()
        }
    }
}

struct RegisterSuccessView: View {
    struct Destination: Hashable {}
    @Environment(\.navigator) var navigator

    var body: some View {
        RegisterSuccessContent(action: { navigator.popToRoot() })
    }
}

struct RegisterSuccessContent: View {
    private static let duration: TimeInterval = 30
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    @State private var countDown: Int = .init(RegisterSuccessContent.duration)

    let action: () -> Void
    var body: some View {
        Scaffold {
            VStack {
                Spacer().height(16)
                Image(.success)
                Spacer().height(32)
                Text("signup_signup_034")
                    .multilineTextAlignment(.center)
                    .themeFont(.title2)
                Spacer().height(8)
                Text("signup_success_content \("30")")
                    .multilineTextAlignment(.center)
                    .themeFont(.body)
                Spacer().height(32)

                Button { action() } label: {
                    Text("common_ok")
                        .frame(maxWidth: .infinity)
                        .padding(12)
                }
                .buttonStyle(.gradient())
            }
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .topBar(
            leadingView: { NavigationButton(imageResource: .close) { action() } },
            trailingView: { Group { MenuBalanceView() } }
        )
        .onReceive(timer) { _ in
            countDown = max(0, countDown - 1)
            if countDown == 0 { action() }
        }
    }
}

#Preview {
    RegisterSuccessContent {}
        .environment(\.theme, .default)
}
