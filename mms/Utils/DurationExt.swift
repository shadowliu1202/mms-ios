import Foundation

extension Duration {
    func toMinuteSecondString() -> String {
        let seconds = components.seconds
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}
