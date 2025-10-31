import SwiftUI
import Theming

struct OtpLoginVerificationView: View {
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError

    @State private var model = OtpLoginVerificationModel()
    @State var showIncorrectOtpHint: Bool = false
    @State var nextOtpAvailableTime: Date = .init().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)

    let mobile: String
    let onBack: () -> Void
    let onClose: () -> Void
    let onFailed: () -> Void

    var body: some View {
        OtpLoginVerificationContent(
            showIncorrectOtpHint: $showIncorrectOtpHint,
            mobile: mobile,
            nextOtpAvailableTime: nextOtpAvailableTime,
            onBack: { onBack() },
            onClose: { onClose() },
            onResendOtp: { model.resendOtp() },
            onVerify: { model.verifyOtp($0) }
        )
        .onConsume(model, handleError) { event in
            switch event {
            case .resent:
                showToast(.init(text: "Verification Code Sent"))
                nextOtpAvailableTime = .init().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)
            case .verified:
                onClose()
            case .failed:
                onFailed()
            case .incorrect:
                showIncorrectOtpHint = true
            }
        }
    }
}

private struct OtpLoginVerificationContent: View {
    private static let resendOtpURL = "app://resendOtp"

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().prepend(Date())

    @State private var resendDisplayTime: String =
        Date().remainingMinutesSeconds(to: Date().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS))
    @State private var resendEnabled: Bool = false
    @State private var otp: String? = nil

    @Binding var showIncorrectOtpHint: Bool

    let mobile: String
    let nextOtpAvailableTime: Date
    let onBack: () -> Void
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
                NavigationButton(imageResource: .chevronLeft) { onBack() }
                Spacer()
                NavigationButton(imageResource: .close) { onClose() }
            }
            .padding(12)
        }
        .onReceive(timer) { _ in updateCountDown() }
        .environment(\.openURL, OpenURLAction { url in
            switch url.absoluteString {
            case OtpLoginVerificationContent.resendOtpURL:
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
                attributed[range].link = URL(string: OtpLoginVerificationContent.resendOtpURL)!
            }
        }

        return attributed
    }
}

#Preview {
    Text("Preview")
        .adaptiveSheet(isPresented: .constant(true)) {
            OtpLoginVerificationContent(
                showIncorrectOtpHint: .constant(false),
                mobile: "1234",
                nextOtpAvailableTime: .distantPast,
                onBack: {},
                onClose: {},
                onResendOtp: {},
                onVerify: { _ in }
            )
            .presentationCornerRadius(24)
        }
        .environment(\.theme, .default)
}
