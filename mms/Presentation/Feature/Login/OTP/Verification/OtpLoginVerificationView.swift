import SwiftUI
import Theming

struct OtpLoginVerificationView: View {
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @Environment(\.configuration) var config

    @State private var model: OtpLoginVerificationModel
    @State var showIncorrectOtpHint: Bool = false
    @State private var showEmailLimitReached: Bool = false
    @State private var showMobileLimitReached: Bool = false
    @State private var showServiceUnavailableAlert: Bool = false
    @State var nextOtpAvailableTime: Date = .init().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)

    let identity: String
    let onBack: () -> Void
    let onClose: () -> Void
    let onFailed: () -> Void

    init(
        identity: String,
        onBack: @escaping () -> Void,
        onClose: @escaping () -> Void,
        onFailed: @escaping () -> Void
    ) {
        model = .init(identity: identity)
        self.identity = identity
        self.onBack = onBack
        self.onClose = onClose
        self.onFailed = onFailed
    }

    var body: some View {
        OtpLoginVerificationContent(
            showIncorrectOtpHint: $showIncorrectOtpHint,
            mobile: identity,
            nextOtpAvailableTime: nextOtpAvailableTime,
            onBack: { onBack() },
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
                        image: .key,
                        content: "common_otp_send_success",
                        type: .general,
                        position: .center
                    )
                )
                nextOtpAvailableTime = .init().addingTimeInterval(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)
            case .verified:
                onClose()
            case .failed:
                onFailed()
            case .incorrect:
                showIncorrectOtpHint = true
            case .resendLimitExceeded:
                showToast(
                    .init(
                        image: .key,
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

private struct OtpLoginVerificationContent: View {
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
                Text("accinfo_security_verification")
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
                NavigationButton(imageResource: .chevronLeft) { onBack() }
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
            OtpLoginVerificationContent(
                showIncorrectOtpHint: .constant(false),
                mobile: "1234",
                nextOtpAvailableTime: .distantPast,
                onBack: {},
                onClose: {},
                onResendOtp: {},
                onVerify: { _ in }
            )
        }
        .environment(\.theme, .default)
}
