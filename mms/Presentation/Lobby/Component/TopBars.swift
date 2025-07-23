import SwiftUI

extension View {
    func mmsBackgroundColor() -> some View {
        background(.themeColor(for: .background), ignoresSafeAreaEdges: .all)
    }

    @ViewBuilder
    func menuTopBar(
        title: LocalizedStringKey? = nil,
        isDrawerOpen: Binding<Bool>,
        trailingView: () -> some View = { EmptyView() },
    ) -> some View {
        gesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.width > 50 {
                        withAnimation {
                            isDrawerOpen.wrappedValue = true
                        }
                    }
                }
        )
        .topBar(
            title: title,
            leadingView: {
                Button {
                    isDrawerOpen.wrappedValue = true
                } label: {
                    Image(systemName: "line.horizontal.3")
                        .resizable()
                        .scaledToFit()
                }
                .frame(width: 24, height: 24)
            },
            trailingView: trailingView
        )
    }

    @ViewBuilder
    func topBar(
        title: LocalizedStringKey? = nil,
        leadingView: () -> some View = { EmptyView() },
        trailingView: () -> some View = { EmptyView() },
    ) -> some View {
        navigationBarHidden(true)
            .safeAreaInset(edge: .top) {
                HStack {
                    leadingView()

                    Spacer()

                    trailingView()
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
