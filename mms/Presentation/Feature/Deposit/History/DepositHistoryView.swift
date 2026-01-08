import Factory
import shared
import SwiftUI

extension View {
    func depositHistoryDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: DepositHistoryView.Destination.self) { _ in
            DepositHistoryView(isDrawerOpen: isDrawerOpen)
        }
    }
}

struct DepositHistoryView: View {
    struct Destination: Hashable {}

    @Environment(\.backToHome) var backToHome
    @Environment(\.dismiss) var dismiss
    @Environment(\.handleError) var handleError
    @Environment(\.navigator) var navigator
    @Environment(\.calendar) var calendar

    @State var model = DepositHistoryModel()

    @Binding var isDrawerOpen: Bool

    var body: some View {
        DepositHistoryContent(
            isDrawerOpen: $isDrawerOpen,
            selectedStatuses: $model.statuses,
            datePickerType: $model.filterType,
            startDate: $model.startDate,
            endDate: $model.endDate,
            totalAmount: model.totalAmount,
            pagingState: model.pagingState,
            onLoadMore: model.loadMore,
            onNavDetail: { navigator.append(DepositLogDetailView.Destination(id: $0.displayId)) },
            onBackToHome: { backToHome() },
            onBack: { dismiss() }
        )
        .onConsume(model, handleError)
        .taskOnConnect(id: model.startDate.description + model.endDate.description) { await model.loadAmount() }
        .onChange(of: model.statuses.description + model.startDate.description + model.endDate.description) {
            model.reset()
        }
    }
}

private struct DepositHistoryContent: View {
    @Environment(\.brandDateFormatter) var brandDateFormatter

    @Binding var isDrawerOpen: Bool
    @Binding var selectedStatuses: [PaymentStatus]
    @Binding var datePickerType: FilterDatePickerType
    @Binding var startDate: Date
    @Binding var endDate: Date

    let totalAmount: CurrencyUnit?
    let pagingState: PagingState<DepositDto.Log>
    let onLoadMore: () -> Void
    let onNavDetail: (DepositDto.Log) -> Void
    let onBackToHome: () -> Void
    let onBack: () -> Void

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                BreadcrumbBackButton(image: .Module.deposit, key: "common_deposit") {
                    onBack()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer().height(16)
                Image(.Segment.history)
                    .frame(width: 64, height: 64)
                Spacer().height(12)
                Text("deposit_history")
                    .themeFont(.title)
                    .bold()
                Spacer().height(8)
                HStack {
                    Text("deposit_history_total")
                    if let totalAmount {
                        Text(totalAmount.denomination())
                    } else {
                        ProgressView()
                    }
                }
                .themeFont(.body)
                .foregroundStyle(.themeColor(for: .textPrimary))

                Spacer().height(32)

                FilterContainer(image: .Filter.type, key: "common_event_type") {
                    MultiSelectFilterGroup(
                        selectedItems: $selectedStatuses,
                        items: DepositHistoryModel.allStatuses
                    )
                }

                Spacer().height(16)

                FilterContainer(image: .Filter.calendar, key: "common_time_range") {
                    FilterDatePickerView(
                        selectedType: $datePickerType,
                        startDate: $startDate,
                        endDate: $endDate
                    )
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }

                Spacer().height(16)

                ForEach(pagingState.data, id: \.displayId) { item in
                    DepositLogView(log: item) { onNavDetail($0) }
                    Spacer().height(16)
                }

                if pagingState.error != nil {
                    VStack {
                        Text("Oops.. error occurred.")
                        Button {
                            onLoadMore()
                        } label: {
                            Text("Retry")
                                .bold()
                                .padding(6)
                        }
                        .buttonStyle(.borderShadow())
                    }
                } else if pagingState.hasMore {
                    Spacer().height(16)

                    ProgressView()
                        .onAppear { onLoadMore() }
                        .id(selectedStatuses.description + startDate.description + endDate.description + pagingState.nextPage.description)
                }

                Spacer().height(32)
            }
            .padding(.horizontal, 16)
        }
        .menuTopBar(onTapLogo: onBackToHome, isDrawerOpen: $isDrawerOpen)
    }
}

#Preview {
    DepositHistoryContent(
        isDrawerOpen: .constant(false),
        selectedStatuses: .constant([]),
        datePickerType: .constant(.last7Days),
        startDate: .constant(Date()),
        endDate: .constant(Date()),
        totalAmount: FiatFactory.shared.create(supportLocale: Philippines(), amount: "9999"),
        pagingState: .init(),
        onLoadMore: {},
        onNavDetail: { _ in },
        onBackToHome: {},
        onBack: {}
    )
    .environment(\.theme, .default)
}
