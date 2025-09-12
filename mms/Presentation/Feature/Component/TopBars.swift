import SwiftUI

extension View {
    func mmsBackgroundColor() -> some View {
        background(.themeColor(for: .background), ignoresSafeAreaEdges: .all)
    }

    @ViewBuilder
    func menuTopBar(
        title: LocalizedStringKey? = nil,
        titleAlignment: HorizontalAlignment = .center,
        isDrawerOpen: Binding<Bool>,
        leadingView: () -> some View = { EmptyView() },
    ) -> some View {
        gesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.width < -50 {
                        withAnimation {
                            isDrawerOpen.wrappedValue = true
                        }
                    }
                }
        )
        .topBar(
            title: title,
            titleAlignment: titleAlignment,
            leadingView: leadingView,
            trailingView: {
                Button {
                    isDrawerOpen.wrappedValue = true
                } label: {
                    Image(systemName: "line.horizontal.3")
                        .resizable()
                        .scaledToFit()
                }
                .frame(width: 24, height: 24)
            }
        )
    }

    @ViewBuilder
    func topBar(
        title: LocalizedStringKey? = nil,
        titleAlignment: HorizontalAlignment = .leading,
        leadingView: () -> some View = { EmptyView() },
        trailingView: () -> some View = { EmptyView() },
    ) -> some View {
        navigationBarHidden(true)
            .safeAreaInset(edge: .top) {
                VStack {
                    HStack {
                        if let title, titleAlignment == .center {
                            ZStack {
                                HStack {
                                    leadingView()
                                    Spacer()
                                    trailingView()
                                }
                                Text(title).frame(maxWidth: .infinity, alignment: .center)
                            }
                        } else {
                            leadingView()
                            if let title {
                                switch titleAlignment {
                                case .leading:
                                    Spacer().width(16)
                                    Text(title)
                                    Spacer()
                                default:
                                    Spacer()
                                }
                            } else {
                                Spacer()
                            }
                            trailingView()
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                }
                .background(.themeColor(for: .topBarBackground))
                .foregroundStyle(.themeColor(for: .textPrimary))
                .font(.system(size: 16, weight: .semibold))
            }
    }
}
