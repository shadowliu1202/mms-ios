import SwiftUI

final class BrandDateFormatter: AbstractBrandDateFormatter {
    private let timeZone: TimeZone

    init(timeZone: TimeZone) {
        self.timeZone = timeZone
    }

    override func format(_ date: Date, using type: DateDisplayType) -> String {
        switch type {
        case .dateTime:
            date.format(with: timeZone, using: "yyyy/MM/dd HH:mm:ss")!
        case .date:
            date.format(with: timeZone, using: "yyyy/MM/dd")!
        case .time:
            date.format(with: timeZone, using: "HH:mm:ss")!
        case .hourMinute:
            date.format(with: timeZone, using: "HH:mm")!
        }
    }
}
