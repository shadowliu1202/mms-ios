import Foundation
import shared
import SwiftUI

struct CsRecordView: View {
    @Environment(\.brandDateFormatter) var formatter
    let record: CustomerServiceDTO.ChatHistoriesHistory
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(formatter.format(record.createDate, using: .dateTime))
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.textPrimary)
            Text(record.title)
                .multilineTextAlignment(.leading)
                .font(.system(size: 14))
                .foregroundStyle(.greyScaleWhite)
                .lineLimit(2)
        }
    }
}

#Preview {
    CsRecordView(
        record: CustomerServiceDTO.ChatHistoriesHistory(
            createDate: KInstant.companion.DISTANT_FUTURE,
            title: String(repeating: "title 123 ", count: 20),
            roomId: "1"
        )
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
