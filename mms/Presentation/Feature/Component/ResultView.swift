import SwiftUI

extension View {
    func resultDestination() -> some View {
        navigationDestination(for: ResultView.Destination.self) { item in
            ResultView(
                title: .init(item.title),
                message: .init(item.message),
                image: item.image,
                action: item.action
            )
        }
    }
}

extension ResultView.Destination: Equatable {
    static func == (lhs: ResultView.Destination, rhs: ResultView.Destination) -> Bool {
        lhs.image == rhs.image &&
            lhs.title == rhs.title &&
            lhs.message == rhs.message
    }
}

extension ResultView.Destination: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(image)
        hasher.combine(title)
        hasher.combine(message)
    }
}

struct ResultView: View {
    struct Destination {
        let image: ImageResource
        let title: String
        let message: String
        let action: () -> Void
    }

    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let image: ImageResource
    let action: () -> Void

    var body: some View {
        Scaffold {
            VStack {
                Spacer().height(16)
                Image(image)
                    .resizable()
                    .frame(width: 64, height: 64)
                Spacer().height(32)
                Text(title)
                    .multilineTextAlignment(.center)
                    .themeFont(.title2)
                Spacer().height(8)
                Text(message)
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
        .mmsTopBar(leadingView: { NavigationButton.close(action) })
    }
}

#Preview {
    ResultView(title: "title", message: "message", image: .Status.succeeded, action: {})
        .environment(\.theme, .default)
}
