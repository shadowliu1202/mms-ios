import Factory
import shared
import SwiftUI

extension View {
    func depositLogDetailDestination() -> some View {
        navigationDestination(for: DepositLogDetailView.Destination.self) { destination in
            DepositLogDetailView(id: destination.id)
        }
    }
}

struct DepositLogDetailView: View {
    struct Destination: Hashable {
        let id: String
    }

    @Environment(\.dismiss) var dismiss
    @Environment(\.handleError) var handleError

    @State var model = DepositLogDetailModel()

    let id: String

    var body: some View {
        DepositLogDetailContent(
            log: model.data,
            onBack: { dismiss() }
        )
        .taskOnConnect { await model.initialize(id: id) }
        .onConsume(model, handleError)
    }
}

private struct DepositLogDetailContent: View {
    @Environment(\.brandDateFormatter) var brandDateFormatter
    @Environment(\.host) var host
    let log: DepositDto.LogDetail?
    let onBack: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                LoadingContainer(log) { log in
                    Image(log.status.iconResource)
                        .resizable()
                        .frame(width: 48, height: 48)
                    Spacer().height(16)
                    Text("deposit_detail")
                        .themeFont(.title2)
                        .bold()
                    Spacer().height(32)

                    VStack(alignment: .leading, spacing: 8) {
                        Divider()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("common_status")
                                .themeFont(.callout)
                                .foregroundStyle(.themeColor(for: .textSecondary))
                            Text(brandDateFormatter.format(log.updateDate, using: .dateTime))
                                .themeFont(.callout)
                                .fontWeight(.medium)
                                .foregroundStyle(.themeColor(for: .textPrimary))
                            Text(log.status.labelKey)
                                .themeFont(.body)
                                .fontWeight(.medium)
                                .foregroundStyle(log.status.style())
                        }
                        Divider()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("common_applytime")
                                .themeFont(.callout)
                                .foregroundStyle(.themeColor(for: .textSecondary))
                            Text(brandDateFormatter.format(log.createDate, using: .dateTime))
                                .themeFont(.body)
                                .fontWeight(.medium)
                                .foregroundStyle(.themeColor(for: .textPrimary))
                        }
                        Divider()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("deposit_id")
                                .themeFont(.callout)
                                .foregroundStyle(.themeColor(for: .textSecondary))
                            Text(log.displayId)
                                .themeFont(.body)
                                .fontWeight(.medium)
                                .foregroundStyle(.themeColor(for: .textPrimary))
                        }
                        Divider()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("common_transactionamount")
                                .themeFont(.callout)
                                .foregroundStyle(.themeColor(for: .textSecondary))
                            Text(log.amount.denomination())
                                .themeFont(.body)
                                .fontWeight(.medium)
                                .foregroundStyle(.themeColor(for: .textPrimary))
                        }
                        Divider()

                        VStack(alignment: .leading, spacing: 0) {
                            Text("common_remark")
                                .themeFont(.callout)
                                .foregroundStyle(.themeColor(for: .textSecondary))
                            Spacer().height(4)
                            if let comment = log.remark.comment {
                                Text(comment)
                            }
                            ForEach(log.remark.logs, id: \.date) { remark in
                                Spacer().height(16)
                                Text(brandDateFormatter.format(remark.date, using: .dateTime))
                                Text(remark.content)
                                Spacer().height(4)
                                Grid {
                                    let itemsPerRow = 3
                                    let rows = ceil(Double(remark.images.count) / Double(itemsPerRow))
                                    ForEach(0 ..< Int(rows), id: \.self) { row in
                                        GridRow {
                                            ForEach(0 ..< itemsPerRow, id: \.self) { index in
                                                if remark.images.count > row * itemsPerRow + index {
                                                    image(remark.images[row * itemsPerRow + index].path())
                                                } else {
                                                    Spacer().frame(maxWidth: .infinity)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .themeFont(.callout)
                        .foregroundStyle(.themeColor(for: .textPrimary))
                    }
                    
                    Spacer().height(32)
                }
            }
            .padding(.horizontal, 32)
        }
        .mmsTopBar(leadingView: { NavigationButton.back(onBack) })
    }

    @ViewBuilder
    private func image(_ image: String) -> some View {
        AsyncImage(
            url: URL(string: host + image),
            content: { image in image.resizable() },
            placeholder: {}
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 8)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(.themeColor(for: .border), lineWidth: 1)
        }
        .scaledToFit()
    }
}

#Preview {
    DepositLogDetailContent(
        log: nil,
        onBack: {}
    )
    .environment(\.theme, .default)
}

private class PreviewImage: HttpImage {
    func path() -> String { "" }
    func thumbnailPath() -> String { "" }
    var imageId: String = ""
}

#Preview {
    DepositLogDetailContent(
        log: .init(
            displayId: "DEP-12345678",
            status: .documentRequired,
            amount: FiatFactory.shared.create(supportLocale: Philippines(), amount: "5000"),
            createDate: .companion.DISTANT_PAST,
            updateDate: .companion.DISTANT_PAST,
            remark: .init(
                comment: "Comment",
                logs: [.init(
                    images: [PreviewImage(), PreviewImage()],
                    content: "Content > Content > Content",
                    date: .companion.DISTANT_FUTURE
                )]
            )
        ),
        onBack: {}
    )
    .environment(
        \.host,
        "https://images.unsplash.com/photo-1579353977828-2a4eab540b9a?q=80&w=1974&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D"
    )
    .environment(\.theme, .default)
}
