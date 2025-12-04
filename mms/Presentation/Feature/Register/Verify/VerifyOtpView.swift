import SwiftUI
import Theming

struct VerifyOtpView: View {
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @Environment(\.configuration) var config
    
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
                showToast(.init(text: "common_otp_send_success"))
            case .verified:
                onVerified()
            case .failed:
                onFailed()
            case .resendLimitExceeded:
                showToast(.init(text: "common_otp_send_fail"))
            case .dailyResendLimitExceeded:
                showLimitReached = true
            case .underMaintenance:
                showServiceUnavailableAlert = true
            case .incorrect:
                showIncorrectOtpHint = true
            }
        }
        .alert("common_service_unavailable", isPresented: $showServiceUnavailableAlert) {
            Button("common_confirm") {}
        } message: {
            Text("common_service_unavailable_try_again")
        }
        .alert("common_tip_title_warm", isPresented: $showLimitReached) {
            Button("common_ok") {}
        } message: {
            Text("common_mobile_send_limit \(config.timeZone.offsetFromMidnight())")
        }
        .confirmationDialog(
            "common_confirm_leaving_title",
            isPresented: $isConfirmLeavingShown,
            titleVisibility: .visible
        ) {
            Button("common_leave", role: .destructive) { onClose() }
        } message: {
            Text("common_confirm_leaving_description")
        }
    }
}

private struct VerifyOtpContent: View {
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
                Text("signup_signup_027")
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

            NavigationButton(imageResource: .close) { onClose() }
                .padding(12)
        }
    }
}

#Preview {
    VerifyOtpView(mobile: "123456789", onClose: {}, onVerified: {},onFailed: {})
        .environment(\.theme, .default)
}
