import Foundation
import SwiftUI

enum DateDisplayType {
    case dateTime
    case date
    case time
    case hourMinute
}

class AbstractBrandDateFormatter {
    func format(_ instant: KInstant, using type: DateDisplayType) -> String {
        format(instant.toDate(), using: type)
    }

    func format(_: Date, using _: DateDisplayType) -> String {
        fatalError()
    }
}

struct DateFormatterKey: EnvironmentKey {
    static var defaultValue: AbstractBrandDateFormatter = BrandDateFormatter.init(timeZone: .current)
}

extension EnvironmentValues {
    var brandDateFormatter: AbstractBrandDateFormatter {
        get { self[DateFormatterKey.self] }
        set { self[DateFormatterKey.self] = newValue }
    }
}

extension View {
    func onBrandDateFormatter(config: ContextConfiguration) -> some View {
        environment(\.brandDateFormatter, BrandDateFormatter.init(timeZone: config.timeZone))
    }
}
