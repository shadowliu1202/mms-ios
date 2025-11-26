import SwiftUI

struct ResendOtpText: View {
    private static let resendOtpURL = "app://resendOtp"
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().prepend(Date())

    @State private var resendDisplayTime: String =
        Date().remainingMinutesSeconds(to: Date().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS))
    @State private var resendEnabled: Bool = false

    let nextOtpAvailableTime: Date
    let onResendOtp: () -> Void

    var body: some View {
        Text(resendClickableString())
            .themeFont(.body)
            .environment(\.openURL, OpenURLAction { url in
                switch url.absoluteString {
                case ResendOtpText.resendOtpURL:
                    onResendOtp()
                    return .handled
                default:
                    return .systemAction
                }
            })
            .onReceive(timer) { _ in updateCountDown() }
    }

    private func resendClickableString() -> AttributedString {
        var attributed = try! AttributedString(markdown: "After \(resendDisplayTime) **Resend Code**")

        if let range = attributed.range(of: "Resend Code") {
            attributed[range].foregroundColor = .primaryDefault.opacity(resendEnabled ? 1 : 0.3)

            if resendEnabled {
                attributed[range].link = URL(string: ResendOtpText.resendOtpURL)!
            }
        }

        return attributed
    }

    private func updateCountDown() {
        resendDisplayTime = Date().remainingMinutesSeconds(to: nextOtpAvailableTime)
        resendEnabled = Date() > nextOtpAvailableTime
    }
}
