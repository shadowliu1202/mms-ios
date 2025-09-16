import SwiftUI

extension View {
    func registerArcadeGraph() -> some View {
        registerArcadeScreen2().registerArcadeScreen3()
    }
}

struct ArcadeScreen: View {
    @Binding var isDrawerOpen: Bool
    @Environment(\.navigator) var navigator
    @Environment(\.backToHome) var backToHome

    var body: some View {
        VStack {
            Spacer()
            Button {
                navigator.append(ArcadeScreen2.Destination())
            } label: {
                Text("ArcadeScreen2")
                    .padding(.horizontal, 8)
                    .padding(.vertical, 12)
                    .foregroundStyle(.gray)
            }

            Spacer()
        }
        .padding(.horizontal, 24)
        .menuTopBar(
            onTapLogo: { backToHome() },
            isDrawerOpen: $isDrawerOpen
        )
    }
}

extension View {
    func registerArcadeScreen2() -> some View {
        navigationDestination(for: ArcadeScreen2.Destination.self) { _ in
            ArcadeScreen2()
        }
    }
}

struct ArcadeScreen2: View {
    struct Destination: Hashable {}
    @Environment(\.navigator) var navigator
    var body: some View {
        VStack {
            Spacer()
            Button {
                navigator.append(ArcadeScreen3.Destination())
            } label: {
                Text("ArcadeScreen3")
                    .padding(.horizontal, 8)
                    .padding(.vertical, 12)
                    .foregroundStyle(.gray)
            }
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

extension View {
    func registerArcadeScreen3() -> some View {
        navigationDestination(for: ArcadeScreen3.Destination.self) { _ in
            ArcadeScreen3()
        }
    }
}

struct ArcadeScreen3: View {
    struct Destination: Hashable {}
    @Environment(\.navigator) var navigator
    var body: some View {
        VStack {
            Spacer()
            Button {
                navigator.popToRoot()
            } label: {
                Text("root")
                    .padding(.horizontal, 8)
                    .padding(.vertical, 12)
                    .foregroundStyle(.gray)
            }
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}
