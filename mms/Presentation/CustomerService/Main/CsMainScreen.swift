import Foundation
import shared
import SwiftUI

extension View {
    func registerCsDestinations(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: CsMainScreen.Destination.self) { _ in
            CsMainScreen(isDrawerOpen: isDrawerOpen)
                .csEditHistoryDestination()
                .chatHistoryDestination()
        }
    }
}

struct CsMainScreen: View {
    struct Destination: Hashable {}

    @Environment(\.navigator) private var navigator
    @Environment(\.enterCs) private var enterCs
    @Environment(\.handleError) private var handleError
    @State private var model: CsMainModel = .init()

    let isDrawerOpen: Binding<Bool>

    var body: some View {
        CsMainView(
            isInChat: model.isInChat,
            pagingState: model.chatHistorySource.state,
            onStartCs: { enterCs() },
            onRecordSelected: { navigator.append(ChatHistoryScreen.Destination(roomId: $0.roomId)) },
            onLoadMore: { model.chatHistorySource.loadNextPage() }
        )
        .menuTopBar(
            title: "customerservice_online",
            isDrawerOpen: isDrawerOpen,
            trailingView: { Button { navigator.append(CsEditHistoryScreen.Destination()) } label: { Text("common_edit") } }
        )
        .onChange(of: model.chatHistorySource.state) {
            if let error = model.chatHistorySource.state.error {
                handleError(error: error)
            }
        }
        .onAppear { model.chatHistorySource.reset() }
    }
}

private struct CsMainView: View {
    let isInChat: Bool
    let pagingState: PagingState<CustomerServiceDTO.ChatHistoriesHistory>
    let onStartCs: () -> Void
    let onRecordSelected: (CustomerServiceDTO.ChatHistoriesHistory) -> Void
    let onLoadMore: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button { onStartCs() } label: {
                HStack(spacing: 10) {
                    Image(isInChat ? .callingDisabled : .calling)
                    Text("customerservice_call_immediately")
                }
                .padding(12)
            }
            .buttonStyle(CallButtonStyle())
            .padding(30)
            .disabled(isInChat)

            Divider()

            ScrollView {
                PagingLazyVStack(
                    pagingState: pagingState,
                    onLoadMore: { onLoadMore() },
                    itemView: { item in
                        VStack(spacing: 0) {
                            CsRecordView(record: item)
                                .padding(.vertical, 24)
                                .padding(.horizontal, 30)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Divider()
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { onRecordSelected(item) }
                    }
                )
            }
        }
        .mmsBackgroundColor()
    }
}

extension CustomerServiceDTO.ChatHistoriesHistory: @retroactive Identifiable {
    public var id: String { roomId }
}

private struct CallButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled: Bool

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .foregroundColor(isEnabled ? .greyScaleWhite : .greyScaleWhite.opacity(0.4))
            .background(
                Group {
                    if isEnabled {
                        RoundedRectangle(cornerRadius: 8)
                            .foregroundColor(.primaryDefault)
                    } else {
                        Color.clear
                    }
                }
            )
            .overlay(
                Group {
                    if !isEnabled {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.textSecondary, lineWidth: 1)
                    }
                }
            )
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

#Preview { PreviewView(isInChat: true) }
#Preview { PreviewView(isInChat: false) }

private struct PreviewView: View {
    let isInChat: Bool
    var body: some View {
        CsMainView(
            isInChat: isInChat,
            pagingState: .init(
                nextPage: 1,
                hasMore: true,
                data: (0 ..< 10).map { index in
                    CustomerServiceDTO.ChatHistoriesHistory(
                        createDate: KInstant.companion.DISTANT_FUTURE,
                        title: String(repeating: "title \(index) ", count: 20),
                        roomId: "\(index)"
                    )
                }
            ),
            onStartCs: {},
            onRecordSelected: { _ in },
            onLoadMore: {}
        )
        .environment(\.theme, .default)
        .preferredColorScheme(.dark)
    }
}
