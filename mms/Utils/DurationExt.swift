import Foundation
import shared

extension Duration {
    func toMinuteSecondString() -> String {
        let seconds = components.seconds
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

extension Kotlinx_datetimeInstant {
    func toDate() -> Date {
        let timeInterval = Double(epochSeconds) + Double(nanosecondsOfSecond) / 1_000_000_000
        return Date(timeIntervalSince1970: timeInterval)
    }
}

extension Date {
    func toInstant() -> Kotlinx_datetimeInstant {
        let timeInterval = timeIntervalSince1970
        let epochSeconds = Int64(timeInterval)
        let fractional = timeInterval - Double(epochSeconds)
        let nanosecondAdjustment = Int32((fractional * 1_000_000_000).rounded())
        return Kotlinx_datetimeInstant.companion.fromEpochSeconds(epochSeconds: epochSeconds, nanosecondAdjustment: nanosecondAdjustment)
    }

    func toDateTimeWrappedString() -> String? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd\nHH:mm:ss"
        return formatter.string(for: self)
    }

    func toDateTimeString() -> String? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.string(for: self)
    }
}
