import SwiftUI

extension View {
    func resultDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: ResultView.Destination.self) { item in
            ResultView(
                isDrawerOpen: isDrawerOpen,
                title: .init(item.title),
                message: .init(item.message),
                image: item.image
            )
        }
    }
}

struct ResultView: View {
    struct Destination: Hashable {
        let image: ImageResource
        let title: String
        let message: String
    }

    @Environment(\.navigator) private var navigator
    @Binding var isDrawerOpen: Bool

    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let image: ImageResource

    var body: some View {
        Scaffold {
            VStack {
                Spacer().height(16)
                Image(image)
                Spacer().height(32)
                Text(title)
                    .multilineTextAlignment(.center)
                    .themeFont(.title2)
                Spacer().height(8)
                Text(message)
                    .multilineTextAlignment(.center)
                    .themeFont(.body)
                Spacer().height(32)
                Button { navigator.popToRoot() } label: {
                    Text("OK")
                        .frame(maxWidth: .infinity)
                        .padding(12)
                }
                .buttonStyle(.gradient())
            }
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .menuTopBar(
            displayLogo: true,
            isDrawerOpen: $isDrawerOpen
        )
    }
}

#Preview {
    ResultView(isDrawerOpen: .constant(false), title: "title", message: "message", image: .success)
        .environment(\.theme, .default)
}
