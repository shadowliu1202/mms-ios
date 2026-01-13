import Foundation
import shared

extension Calendar {
    static func current(with timeZone: TimeZone, using locale: Locale) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        calendar.firstWeekday = 1
        calendar.locale = locale
        return calendar
    }
}

extension Duration {
    static func fromKotlinDuration(_ value: Int64) -> Duration {
        .nanoseconds(value / 2)
    }

    func toMinuteSecondString() -> String {
        let seconds = components.seconds
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02lld:%02d", minutes, remainingSeconds)
    }
}

extension KInstant {
    func toDate() -> Date {
        let timeInterval = Double(epochSeconds) + Double(nanosecondsOfSecond) / 1_000_000_000
        return Date(timeIntervalSince1970: timeInterval)
    }
}

extension KLocalDate {
    func atStartOf(using calendar: Calendar) -> Date {
        calendar.date(
            from: .init(
                year: Int(year),
                month: Int(monthNumber),
                day: Int(dayOfMonth),
                hour: 0,
                minute: 0,
                second: 0
            )
        )!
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

    func remainingMinutesSeconds(to targetDate: Date) -> String {
        if self < targetDate {
            let components = Calendar.current.dateComponents([.minute, .second], from: self, to: targetDate)
            if let minutes = components.minute, let seconds = components.second {
                return String(format: "%02d:%02d", minutes, seconds)
            }
        }
        return "00:00"
    }

    func format(with timeZone: TimeZone, using format: String) -> String? {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.timeZone = timeZone

        return formatter.string(for: self)
    }

    func getRemainSeconds() -> Duration {
        let countDownSeconds = Int(ceil(timeIntervalSince1970 - Date().timeIntervalSince1970))
        return if countDownSeconds <= 0 { .zero } else { .seconds(countDownSeconds) }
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
