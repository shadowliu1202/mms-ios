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
        .alert("common_service_unavailable", isPresented: $showServiceUnavailableAlert) {
            Button("Confirm") {}
        } message: {
            Text("common_service_unavailable_try_again")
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
                showToast(.init(text: "common_otp_send_success"))
            case .verified:
                onVerified()
            case .failed:
                onFailed()
            case .incorrect:
                showIncorrectOtpHint = true
            case .resendLimitExceeded:
                showToast(.init(text: "common_otp_send_fail"))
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

                Text(try! AttributedString(markdown: String(localized: "accinfo_verify_content \(mobile)")))
                    .multilineTextAlignment(.center)
                    .themeFont(.body)
                Spacer().height(24)
                
                OtpTextField(otp: $otp, showIncorrectOtpHint: $showIncorrectOtpHint, onVerify: onVerify)

                Spacer().height(24)

                ResendOtpText(nextOtpAvailableTime: nextOtpAvailableTime, onResendOtp: onResendOtp)
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(32)

            HStack(spacing: 0) {
                Spacer()
                NavigationButton(imageResource: .close) { onClose() }
            }
            .padding(12)
        }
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
