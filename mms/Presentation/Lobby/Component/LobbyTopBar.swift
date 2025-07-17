import SwiftUI

struct NavigationButton {
    enum IconType {
        case home, cancel, back
    }

    let type: IconType
    let action: () -> Void
}

struct NavigationAction {
    let view: () -> AnyView
    let action: () -> Void
}

extension View {
    func mmsBackgroundColor() -> some View {
        background(.themeColor(for: .background), ignoresSafeAreaEdges: .all)
    }

    @ViewBuilder
    func lobbyTopBar(
        navigationButton: NavigationButton,
        title: LocalizedStringKey? = nil,
        actions: [NavigationAction] = []
    ) -> some View {
        navigationBarHidden(true)
            .safeAreaInset(edge: .top) {
                HStack {
                    Button {
                        navigationButton.action()
                    } label: {
                        let image = switch navigationButton.type {
                        case .home:
                            Image(systemName: "line.horizontal.3")
                        case .cancel:
                            Image(systemName: "xmark")
                        case .back:
                            Image(.arrowLeft)
                        }

                        image
                            .resizable()
                            .scaledToFit()
                    }
                    .frame(width: 24, height: 24)

                    Spacer()

                    ForEach(Array(actions.enumerated()), id: \.offset) { _, action in
                        Button { action.action() } label: { action.view() }
                    }
                }
                .overlay { if let title { Text(title) } }
                .padding(.horizontal, 30)
                .padding(.vertical, 12)
                .foregroundStyle(.greyScaleIcon)
                .font(.system(size: 16, weight: .semibold))
                .background(.greyScaleDefault.opacity(0.9))
            }
    }
}
