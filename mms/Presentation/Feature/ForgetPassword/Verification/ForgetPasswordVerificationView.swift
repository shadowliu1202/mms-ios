import SwiftUI
import Theming

struct ForgetPasswordVerificationView: View {
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError

    @State private var model: ForgetPasswordVerificationModel
    @State private var showIncorrectOtpHint = false
    @State private var showEmailLimitReached: Bool = false
    @State private var showMobileLimitReached: Bool = false
    @State private var showServiceUnavailableAlert: Bool = false
    @State private var nextOtpAvailableTime: Date = .init().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)

    let identity: String
    let onClose: () -> Void
    let onFailed: () -> Void
    let onVerified: () -> Void

    init(
        identity: String,
        onClose: @escaping () -> Void,
        onFailed: @escaping () -> Void,
        onVerified: @escaping () -> Void
    ) {
        self.model = .init(identity: identity)
        self.identity = identity
        self.onClose = onClose
        self.onFailed = onFailed
        self.onVerified = onVerified
    }

    var body: some View {
        ForgetPasswordVerificationContent(
            showIncorrectOtpHint: $showIncorrectOtpHint,
            mobile: identity,
            nextOtpAvailableTime: nextOtpAvailableTime,
            onClose: { onClose() },
            onResendOtp: { model.resendOtp() },
            onVerify: { model.verifyOtp($0) }
        )
        .alert("Service Unavailable", isPresented: $showServiceUnavailableAlert) {
            Button("Confirm") {}
        } message: {
            Text("The service is currently unavailable. Please try again later.")
        }
        .alert("Notice", isPresented: $showEmailLimitReached) {
            Button("OK") {}
        } message: {
            Text("This Email has reached the Sending Limit. Please try again at 08:00 the next day.")
        }
        .alert("Notice", isPresented: $showMobileLimitReached) {
            Button("OK") {}
        } message: {
            Text("This Mobile Number has reached the Sending Limit. Please try again at 08:00 the next day.")
        }
        .onConsume(model, handleError) { event in
            switch event {
            case .resent:
                showToast(.init(text: "Verification Code Sent"))
            case .verified:
                onVerified()
            case .failed:
                onFailed()
            case .incorrect:
                showIncorrectOtpHint = true
            case .resendLimitExceeded:
                showToast(.init(text: "Failed to send Verification Code"))
            case .emailDailyResendLimitExceeded:
                showEmailLimitReached = true
            case .mobileDailyResendLimitExceeded:
                showMobileLimitReached = true
            case .underMaintenance:
                showServiceUnavailableAlert = true
            }
        }
    }
}

private struct ForgetPasswordVerificationContent: View {
    private static let resendOtpURL = "app://resendOtp"

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().prepend(Date())

    @State private var resendDisplayTime: String =
        Date().remainingMinutesSeconds(to: Date().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS))

    @State private var resendEnabled: Bool = false

    @State private var otp: String? = nil
    @Binding var showIncorrectOtpHint: Bool

    let mobile: String
    let nextOtpAvailableTime: Date
    let onClose: () -> Void
    let onResendOtp: () -> Void
    let onVerify: (String) -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack {
                Image(.key)
                Spacer().height(16)
                Text("Security Verification")
                    .themeFont(.title2)
                    .bold()
                Spacer().height(8)

                Text(try! AttributedString(markdown: "Enter the verification code sent to **\(mobile)**"))
                    .multilineTextAlignment(.center)
                    .themeFont(.body)
                Spacer().height(24)
                TextField(
                    "",
                    text: $otp ?? "",
                    prompt: Text("Verification Code")
                        .fontWeight(.regular)
                        .foregroundStyle(.themeColor(for: .textTertiary))
                )
                .numericOnly(text: $otp)
                .textContentType(.oneTimeCode)
                .keyboardType(.numberPad)
                .textFieldStyle(
                    OtpTextFieldStyle(
                        trailingView: Button(
                            action: { onVerify(otp!) },
                            label: {
                                Text("Verify")
                                    .themeFont(.callout)
                                    .fontWeight(.medium)
                                    .padding(8)
                            }
                        )
                        .buttonStyle(.gradient(cornerRadius: 8))
                        .disabled(!otpVerification)
                    )
                )
                .themeFont(.headline)
                .bold()
                .mmsPopover(isPresented: $showIncorrectOtpHint) {
                    Group { Text("The verification code is incorrect!") }
                        .presentationBackground(.themeColor(for: .statusWarning))
                        .foregroundStyle(.themeColor(for: .onStatusWarning))
                }

                Spacer().height(24)

                Text(resendClickableString())
                    .themeFont(.body)
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(32)

            HStack(spacing: 0) {
                Spacer()
                NavigationButton(imageResource: .close) { onClose() }
            }
            .padding(12)
        }
        .onReceive(timer) { _ in updateCountDown() }
        .environment(\.openURL, OpenURLAction { url in
            switch url.absoluteString {
            case ForgetPasswordVerificationContent.resendOtpURL:
                onResendOtp()
                return .handled
            default:
                return .systemAction
            }
        })
    }

    private var otpVerification: Bool { otp?.count == 6 && otp?.allSatisfy(\.isNumber) == true }

    private func updateCountDown() {
        resendDisplayTime = Date().remainingMinutesSeconds(to: nextOtpAvailableTime)
        resendEnabled = Date() > nextOtpAvailableTime
    }

    private func resendClickableString() -> AttributedString {
        var attributed = try! AttributedString(markdown: "After \(resendDisplayTime) **Resend Code**")

        if let range = attributed.range(of: "Resend Code") {
            attributed[range].foregroundColor = .primaryDefault.opacity(resendEnabled ? 1 : 0.3)

            if resendEnabled {
                attributed[range].link = URL(string: ForgetPasswordVerificationContent.resendOtpURL)!
            }
        }

        return attributed
    }
}

#Preview {
    Text("Preview")
        .adaptiveSheet(isPresented: .constant(true)) {
            ForgetPasswordVerificationContent(
                showIncorrectOtpHint: .constant(false),
                mobile: "1234",
                nextOtpAvailableTime: .distantPast,
                onClose: {},
                onResendOtp: {},
                onVerify: { _ in }
            )
            .presentationCornerRadius(24)
        }
        .environment(\.theme, .default)
}
