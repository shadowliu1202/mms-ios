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

extension KInstant {
    func toDate() -> Date {
        let timeInterval = Double(epochSeconds) + Double(nanosecondsOfSecond) / 1_000_000_000
        return Date(timeIntervalSince1970: timeInterval)
    }

    func toHourMinuteString() -> String {
        toDate().toHourMinuteString()
    }
}

extension KLocalDate {
    func atStartOf(timeZone: TimeZone) -> Date {
        let calendar = Calendar.current
        let components = DateComponents(
            timeZone: timeZone,
            year: Int(year),
            month: Int(monthNumber),
            day: Int(dayOfMonth),
            hour: 0,
            minute: 0,
            second: 0
        )
        return calendar.date(from: components)!
    }
}

extension Date {
    func toInstant() -> KInstant {
        let timeInterval = timeIntervalSince1970
        let epochSeconds = Int64(timeInterval)
        let fractional = timeInterval - Double(epochSeconds)
        let nanosecondAdjustment = Int32((fractional * 1_000_000_000).rounded())
        return KInstant.companion.fromEpochSeconds(epochSeconds: epochSeconds, nanosecondAdjustment: nanosecondAdjustment)
    }

    func toDateTimeWrappedString() -> String? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd\nHH:mm:ss"
        return formatter.string(for: self)
    }

    func toDateTimeString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.string(for: self)!
    }

    func toDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        return formatter.string(for: self)!
    }

    func toTimeString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(for: self)!
    }

    func toHourMinuteString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(for: self)!
    }

    func remainingMinutesSeconds(to targetDate: Date) -> String {
        if self < targetDate {
            let components = Calendar.current.dateComponents([.minute, .second], from: self, to: targetDate)
            if let minutes = components.minute, let seconds = components.second {
                return String(format: "%02d:%02d", minutes, seconds)
            }
        }
        return "00:00"
    }
}

extension TimeZone {
    func offsetFromMidnight() -> String {
        let seconds = secondsFromGMT()
        let hourOffset = seconds / 3600
        var localHour = hourOffset % 24
        if localHour < 0 { localHour += 24 }

        return String(format: "%02d:00", localHour)
    }
}
