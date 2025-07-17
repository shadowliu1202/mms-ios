import shared
import SwiftUI

extension View {
    func csEditHistoryDestination() -> some View {
        navigationDestination(for: CsEditHistoryScreen.Destination.self) { _ in
            CsEditHistoryScreen()
        }
    }
}

struct CsEditHistoryScreen: View {
    struct Destination: Hashable {}

    @Environment(\.dismiss) var dismiss
    @Environment(\.handleError) var handleError
    @State private var model: CsEditHistoryModel = .init()

    var body: some View {
        CsEditHistoryView(
            pagingState: model.chatHistorySource.state,
            onPopBack: { dismiss() },
            onLoadMore: { model.chatHistorySource.loadNextPage() },
            onDelete: { model.delete($0, by: $1) }
        )
        .onChange(of: model.chatHistorySource.state){
            if let error = model.chatHistorySource.state.error{
                handleError(error: error)
            }
        }
        .onConsume(model, handleError) { event in
            switch event {
            case .deleted:
                dismiss()
            }
        }
    }
}

struct CsEditHistoryView: View {
    let pagingState: PagingState<CustomerServiceDTO.ChatHistoriesHistory>
    let onPopBack: () -> Void
    let onLoadMore: () -> Void
    let onDelete: (CsHistorySelectionStrategy, [CustomerServiceDTO.ChatHistoriesHistory]) -> Void
    @State private var selectionStrategy: CsHistorySelectionStrategy = .include
    @State private var selectedItems: [CustomerServiceDTO.ChatHistoriesHistory] = []
    var body: some View {
        VStack(spacing: 0) {
            Text("customerservice_history_edit_title")
                .font(.system(size: 24, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(30)

            selectionModeButton()
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, alignment: .trailing)

            Spacer().frame(height: 16)

            ScrollView {
                PagingLazyVStack(
                    pagingState: pagingState,
                    onLoadMore: { onLoadMore() },
                    itemView: { item in
                        VStack(spacing: 0) {
                            HStack(spacing: 0) {
                                CsRecordView(record: item)
                                    .padding(.vertical, 24)
                                    .padding(.leading, 30)
                                    .padding(.trailing, 16)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                let isSelected: Bool = switch selectionStrategy {
                                case .include:
                                    selectedItems.contains(item)
                                case .exclude:
                                    !selectedItems.contains(item)
                                }

                                Image(isSelected ? .multiSelectionChecked : .multiSelectionUnchecked)

                                Spacer().frame(width: 16)
                            }
                            Divider()
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedItems.contains(item) {
                                selectedItems.removeAll { $0.id == item.id }
                            } else {
                                selectedItems.append(item)
                            }
                        }
                    }
                )
            }
        }
        .mmsBackgroundColor()
        .lobbyTopBar(navigationButton: .init(type: .back, action: { onPopBack() }))
        .safeAreaInset(edge: .bottom) {
            Button(action: { onDelete(selectionStrategy, selectedItems) }) {
                let text: LocalizedStringKey = switch selectionStrategy {
                case .include:
                    selectedItems.count == pagingState.totalCount ?
                        "common_delete_all" : "common_delete_count \(String(selectedItems.count))"

                case .exclude:
                    selectedItems.count == 0 ?
                        "common_delete_all" : "common_delete_count \(String(pagingState.totalCount - selectedItems.count))"
                }

                Text(text)
                    .padding(10)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.fill)
            .padding(.horizontal, 30)
            .padding(.vertical, 16)
            .background(.themeColor(for: .background))
        }
    }

    @ViewBuilder
    private func selectionModeButton() -> some View {
        let isAllLoaded = !pagingState.hasMore
        let allItemsSelected = pagingState.data.allSatisfy { selectedItems.contains($0) }
        let shouldShowUnselectAll: Bool =
            switch selectionStrategy {
            case .include:
                isAllLoaded && allItemsSelected
            case .exclude:
                selectedItems.isEmpty
            }

        Button {
            selectionStrategy = if shouldShowUnselectAll { .include } else { .exclude }
            selectedItems = []
        } label: {
            Text(shouldShowUnselectAll ? "common_unselect_all" : "common_select_all")
                .foregroundStyle(.complementaryDefault)
        }
    }
}

#Preview {
    CsEditHistoryView(
        pagingState: .init(
            nextPage: 1,
            hasMore: true,
            data: (0 ..< 10).map { index in
                CustomerServiceDTO.ChatHistoriesHistory(
                    createDate: KInstant.companion.DISTANT_FUTURE,
                    title: String(repeating: "title \(index) ", count: 20),
                    roomId: "\(index)"
                )
            },
            totalCount: 10
        ),
        onPopBack: {},
        onLoadMore: {},
        onDelete: { _, _ in }
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
