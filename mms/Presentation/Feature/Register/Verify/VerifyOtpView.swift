import SwiftUI
import Theming

struct VerifyOtpView: View {
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    
    @State private var model = VerifyOtpModel()
    @State private var isConfirmLeavingShown: Bool = false
    @State private var showLimitReached: Bool = false
    @State private var showServiceUnavailableAlert: Bool = false
    @State var showIncorrectOtpHint: Bool = false
    @State var nextOtpAvailableTime: Date = .init().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)

    let mobile: String
    let onClose: () -> Void
    let onVerified: () -> Void
    let onFailed: () -> Void

    var body: some View {
        VerifyOtpContent(
            otp: $model.otp,
            otpVerification: model.otpVerification,
            showIncorrectOtpHint: $showIncorrectOtpHint,
            mobile: mobile,
            nextOtpAvailableTime: nextOtpAvailableTime,
            onClose: { isConfirmLeavingShown = true },
            onResendOtp: { model.resendOtp() },
            onVerify: { model.verifyOtp($0) }
        )
        .onConsume(model, handleError) { event in
            switch event {
            case .resent:
                showToast(.init(text: "Verification Code Sent"))
            case .verified:
                onVerified()
            case .failed:
                onFailed()
            case .resendLimitExceeded:
                showToast(.init(text: "Failed to send Verification Code"))
            case .dailyResendLimitExceeded:
                showLimitReached = true
            case .underMaintenance:
                showServiceUnavailableAlert = true
            case .incorrect:
                showIncorrectOtpHint = true
            }
        }
        .alert("Service Unavailable", isPresented: $showServiceUnavailableAlert) {
            Button("Confirm") {}
        } message: {
            Text("The service is currently unavailable. Please try again later.")
        }
        .alert("Notice", isPresented: $showLimitReached) {
            Button("OK") {}
        } message: {
            Text("This Mobile Number has reached the Sending Limit. Please try again at 08:00 the next day.")
        }
        .confirmationDialog(
            "Confirm leaving?",
            isPresented: $isConfirmLeavingShown,
            titleVisibility: .visible
        ) {
            Button("Leave", role: .destructive) { onClose() }
        } message: {
            Text("You will lose current page.")
        }
    }
}

private struct VerifyOtpContent: View {
    private static let resendOtpURL = "app://resendOtp"

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().prepend(Date())

    @State private var resendDisplayTime: String =
        Date().remainingMinutesSeconds(to: Date().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS))

    @State private var resendEnabled: Bool = false

    @Binding var otp: String?
    let otpVerification: Bool
    @Binding var showIncorrectOtpHint: Bool

    let mobile: String
    let nextOtpAvailableTime: Date
    let onClose: () -> Void
    let onResendOtp: () -> Void
    let onVerify: (String) -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack {
                Image(.mobileVerify)
                Spacer().height(16)
                Text("Confirm Your Phone")
                    .themeFont(.title2)
                    .bold()
                Spacer().height(8)

                Text(try! AttributedString(markdown: "Enter the verification code sent to your phone: **\(mobile)**"))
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

            NavigationButton(imageResource: .close) { onClose() }
                .padding(12)
        }
        .onReceive(timer) { _ in updateCountDown() }
        .environment(\.openURL, OpenURLAction { url in
            switch url.absoluteString {
            case VerifyOtpContent.resendOtpURL:
                onResendOtp()
                return .handled
            default:
                return .systemAction
            }
        })
    }

    private func updateCountDown() {
        resendDisplayTime = Date().remainingMinutesSeconds(to: nextOtpAvailableTime)
        resendEnabled = Date() > nextOtpAvailableTime
    }

    private func resendClickableString() -> AttributedString {
        var attributed = try! AttributedString(markdown: "After \(resendDisplayTime) **Resend Code**")

        if let range = attributed.range(of: "Resend Code") {
            attributed[range].foregroundColor = .primaryDefault.opacity(resendEnabled ? 1 : 0.3)

            if resendEnabled {
                attributed[range].link = URL(string: VerifyOtpContent.resendOtpURL)!
            }
        }

        return attributed
    }
}



#Preview {
    VerifyOtpView(mobile: "123456789", onClose: {}, onVerified: {},onFailed: {})
        .environment(\.theme, .default)
}
