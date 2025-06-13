import Combine
import Foundation
import shared
import SwiftUI

private enum DialogType {
    case exceedSendLimit, confirmExitFlow
}

extension View {
    func resetPasswordStep2Destination() -> some View {
        navigationDestination(
            for: ResetPasswordStep2Route.Destination.self,
            destination: { route in
                ResetPasswordStep2Route(accountType: route.type, identity: route.identity)
            }
        )
    }
}

struct ResetPasswordStep2Route: View {
    struct Destination: Hashable {
        let type: AccountSelection
        let identity: String
    }

    @StateObject private var otpVerification = OtpVerification()
    let accountType: AccountSelection
    let identity: String

    var body: some View {
        ResetPasswordStep2View(
            otpVerification: otpVerification, selectMethod: accountType, selectAccount: identity
        )
    }
}

struct ResetPasswordStep2View: View {
    @Environment(\.showToast) var showToast
    @Environment(\.navigator) var navigator

    @ObservedObject var otpVerification: OtpVerification
    @State private var errorKey: LocalizedStringKey?
    @State private var dialogType: DialogType?
    let selectMethod: AccountSelection
    let selectAccount: String

    private let errorDestination = ErrorPage.Destination(
        title: "login_resetpassword_fail_title",
        message: nil,
        button: "common_back",
        backAction: nil
    )

    var body: some View {
        Content(
            selectMethod: selectMethod,
            accountIdentity: selectAccount,
            errorKey: errorKey,
            remainDuration: otpVerification.resendDuration,
            otpCode: $otpVerification.otpCode,
            isOtpValid: otpVerification.isOtpValid,
            onClickVerified: { otp in otpVerification.verifyResetOtp(otpCode: otp) },
            onClickResend: { otpVerification.resendOtp() },
            onPopBack: { dialogType = .confirmExitFlow }
        )
        .onChange(of: otpVerification.otpCode) { errorKey = nil }
        .onConsume(otpVerification) { event in
            switch event {
            case .verified:
                navigator.append(ResetPasswordStep3Route.Destination())
            case .exceedResendLimit:
                dialogType = .exceedSendLimit
            case .fatalError:
                navigator.append(errorDestination)
            case .resendSuccess:
                showToast(toastItem: .init(text: "common_otp_send_success", type: .success))
            case .otpCheckError:
                errorKey = "register_step3_incorrect_otp"
            }
        }
        .step2Dialog(dialogType: $dialogType, accountType: selectMethod) {
            navigator.popToRoot()
        } onNavErrorPage: {
            navigator.append(errorDestination)
        }
    }
}

private struct Content: View {
    let selectMethod: AccountSelection
    let accountIdentity: String
    let errorKey: LocalizedStringKey?
    let remainDuration: Duration
    @Binding var otpCode: String
    let isOtpValid: Bool
    let onClickVerified: (String) -> Void
    let onClickResend: () -> Void
    let onPopBack: () -> Void
    var body: some View {
        LandingViewScaffold(navItem: .close { onPopBack() }, items: [.cs()]) {
            VStack(spacing: 0) {
                Group {
                    Text("login_resetpassword_step2_title_1")
                    Text(
                        selectMethod == .mobile
                            ? "login_resetpassword_step2_verify_by_phone_title"
                            : "login_resetpassword_step2_verify_by_email_title"
                    )
                    .font(.system(size: 24, weight: .semibold))

                    Spacer().frame(height: 12)

                    Text(
                        selectMethod == .mobile ? "common_otp_hint_mobile" : "common_otp_hint_email"
                    )
                    Text(accountIdentity)
                }
                .font(.system(size: 14, weight: .medium))
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 30)

                if let key = errorKey {
                    errorMessage(key)
                }

                TextField("OTP", text: $otpCode)

                Spacer(minLength: 40)

                Button("common_verify") {
                    onClickVerified(otpCode)
                }
                .disabled(!isOtpValid)

                Spacer(minLength: 24)

                ResendHint(
                    remainDuration: remainDuration, accountType: selectMethod,
                    onResend: onClickResend
                )
            }
            .padding(.horizontal, 30)
        }
    }

    @ViewBuilder
    private func errorMessage(_ key: LocalizedStringKey) -> some View {
        Group {
            Text(key)
            Spacer().frame(height: 12)
        }
    }
}

private struct ResendHint: View {
    let remainDuration: Duration
    let accountType: AccountSelection
    let onResend: () -> Void

    var body: some View {
        (Text("common_otp_resend_tips \(remainDuration.toMinuteSecondString())")
            + Text(" ")
            + Text("common_resendotp_link"))
            .tint(
                remainDuration == .zero
                    ? .primaryDefault : Color(uiColor: .primaryDefault.withAlphaComponent(0.5))
            )
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
            .font(.system(size: 14, weight: .regular))
            .environment(
                \.openURL,
                OpenURLAction { _ in
                    if remainDuration == .zero { onResend() }
                    return .handled
                }
            )

        if accountType == .email {
            Text("common_email_spam_check")
                .font(.system(size: 14))
                .frame(maxWidth: .infinity)
        }
    }
}

private extension View {
    @ViewBuilder
    func step2Dialog(
        dialogType: Binding<DialogType?>,
        accountType: AccountSelection,
        onPopToRoot: @escaping () -> Void,
        onNavErrorPage: @escaping () -> Void
    ) -> some View {
        switch dialogType.wrappedValue {
        case .none:
            self

        case .confirmExitFlow:
            mmsDialog(
                isPresented: true,
                title: "common_confirm_cancel_operation",
                content: "login_resetpassword_cancel_content",
                leftAction: .init(
                    text: "common_cancel", onTrigger: { dialogType.wrappedValue = nil }
                ),
                rightAction: .init(
                    text: "common_confirm",
                    onTrigger: {
                        onPopToRoot()
                        dialogType.wrappedValue = nil
                    }
                )
            )

        case .exceedSendLimit:
            mmsDialog(
                isPresented: true,
                title: "common_tip_title_warm",
                content: accountType == .mobile
                    ? "common_sms_otp_exeed_send_limit" : "common_email_otp_exeed_send_limit",
                confirmAction: .init(
                    text: "common_close",
                    onTrigger: {
                        onNavErrorPage()
                        dialogType.wrappedValue = nil
                    }
                )
            )
        }
    }
}

struct ResetPasswordStep2View_Previews: PreviewProvider {
    static var previews: some View {
        Content(
            selectMethod: .email,
            accountIdentity: "test@test.com",
            errorKey: nil,
            remainDuration: .zero,
            otpCode: .constant(""),
            isOtpValid: false,
            onClickVerified: { _ in },
            onClickResend: {},
            onPopBack: {}
        )
    }
}
