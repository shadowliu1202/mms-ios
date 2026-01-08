import SwiftUI

extension View {
    func mmsBackgroundColor() -> some View {
        background(.themeColor(for: .background), ignoresSafeAreaEdges: .all)
    }

    @ViewBuilder
    func menuTopBar(
        displayLogo: Bool = true,
        onTapLogo: (() -> Void)? = nil,
        isDrawerOpen: Binding<Bool>,
        trailingView: () -> some View = { EmptyView() },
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
            leadingView: {
                Group {
                    if displayLogo {
                        Image(.Logo.mini)
                            .onTapGesture { onTapLogo?() }
                    }
                }
            },
            trailingView: {
                Group {
                    trailingView()
                    MenuBalanceView()
                    Button {
                        isDrawerOpen.wrappedValue = true
                    } label: {
                        Image(systemName: "line.horizontal.3")
                            .resizable()
                            .scaledToFit()
                    }
                    .frame(width: 24, height: 24)
                }
            }
        )
    }

    @ViewBuilder
    func mmsTopBar(
        title: LocalizedStringKey? = nil,
        titleAlignment: HorizontalAlignment = .leading,
        leadingView: () -> some View = { EmptyView() },
        trailingView: () -> some View = { EmptyView() },
    ) -> some View {
        topBar(
            title: title,
            titleAlignment: titleAlignment,
            leadingView: leadingView,
            trailingView: {
                Group {
                    trailingView()
                    MenuBalanceView()
                }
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
                                HStack(spacing: 0) {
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
