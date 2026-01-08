import SwiftUI
import Theming

struct ResetPasswordVerificationView: View {
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @Environment(\.configuration) var config

    @State private var model: ResetPasswordVerificationModel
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
        ResetPasswordVerificationContent(
            showIncorrectOtpHint: $showIncorrectOtpHint,
            identity: identity,
            nextOtpAvailableTime: nextOtpAvailableTime,
            onClose: { onClose() },
            onResendOtp: { model.resendOtp() },
            onVerify: { model.verifyOtp($0) }
        )
        .alert("common_service_unavailable", isPresented: $showServiceUnavailableAlert) {
            Button("common_confirm") {}
        } message: {
            Text("common_service_unavailable_try_again")
        }
        .alert("common_kindly_remind", isPresented: $showEmailLimitReached) {
            Button("common_ok") {}
        } message: {
            Text("common_email_send_limit \(config.timeZone.offsetFromMidnight())")
        }
        .alert("common_kindly_remind", isPresented: $showMobileLimitReached) {
            Button("common_ok") {}
        } message: {
            Text("common_mobile_send_limit \(config.timeZone.offsetFromMidnight())")
        }
        .onConsume(model, handleError) { event in
            switch event {
            case .resent:
                showToast(
                    .init(
                        image: .Segment.key,
                        content: "common_otp_send_success",
                        type: .general,
                        position: .center
                    )
                )
            case .verified:
                onVerified()
            case .failed:
                onFailed()
            case .incorrect:
                showIncorrectOtpHint = true
            case .resendLimitExceeded:
                showToast(
                    .init(
                        image: .Segment.key,
                        content: "common_otp_send_fail",
                        type: .error,
                        position: .center
                    )
                )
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

private struct ResetPasswordVerificationContent: View {
    @State private var otp: String? = nil
    @Binding var showIncorrectOtpHint: Bool

    let identity: String
    let nextOtpAvailableTime: Date
    let onClose: () -> Void
    let onResendOtp: () -> Void
    let onVerify: (String) -> Void

    private var isEmail :Bool {
        return identity.contains("@")
    }
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack {
                Image(.Segment.key)
                Spacer().height(16)
                Text(isEmail ? "accinfo_verify_email" : "accinfo_verify_phone")
                    .themeFont(.title2)
                    .bold()
                Spacer().height(8)

                Text(try! AttributedString(markdown: String(localized: "accinfo_verify_content \("**\(identity)**")")))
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
                NavigationButton.close(onClose)
            }
            .padding(12)
        }
    }
}

#Preview {
    Text("Preview")
        .adaptiveSheet(isPresented: .constant(true)) {
            ResetPasswordVerificationContent(
                showIncorrectOtpHint: .constant(false),
                identity: "1234",
                nextOtpAvailableTime: .distantPast,
                onClose: {},
                onResendOtp: {},
                onVerify: { _ in }
            )
        }
        .environment(\.theme, .default)
}
