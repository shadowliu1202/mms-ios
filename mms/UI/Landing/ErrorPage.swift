import Foundation
import SwiftUI

extension View {
    func errorDestination() -> some View {
        navigationDestination(for: ErrorPage.Destination.self) { destination in
            ErrorPage(
                title: .init(destination.title ?? ""),
                message: .init(destination.message ?? ""),
                button: .init(destination.button),
                backAction: { destination.backAction?() }
            )
        }
    }
}

struct ErrorPage: View {
    struct Destination: Hashable {
        let title: String?
        let message: String?
        let button: String
        let backAction: (() -> Void)?

        static func == (lhs: Destination, rhs: Destination) -> Bool {
            lhs.title == rhs.title && lhs.message == rhs.message && lhs.button == rhs.button
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(title)
            hasher.combine(message)
            hasher.combine(button)
        }
    }

    @Environment(\.navigator) var navigator
    private(set) var title: LocalizedStringKey? = nil
    private(set) var message: LocalizedStringKey? = nil
    private(set) var button: LocalizedStringKey = "common_back"
    private(set) var backAction: (() -> Void)? = nil

    var body: some View {
        LandingViewScaffold(navItem: .empty(), items: [.cs()]) {
            VStack(spacing: 40) {
                Image("Failed")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 96, height: 96)

                VStack(spacing: 12) {
                    Text(title ?? "")
                        .font(.system(size: 24, weight: .semibold))

                    if let message {
                        Text(message)
                            .font(.system(size: 14, weight: .medium))
                    }
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

                Button(
                    button,
                    action: {
                        if let backAction {
                            backAction()
                        } else {
                            navigator.popToRoot()
                        }
                    }
                )
            }
            .padding(.horizontal, 30)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}

struct ErrorPage_Previews: PreviewProvider {
    static var previews: some View {
        ErrorPage(title: "login_resetpassword_fail_title")
            .environment(\.locale, .init(identifier: "zh-cn"))
    }
}
