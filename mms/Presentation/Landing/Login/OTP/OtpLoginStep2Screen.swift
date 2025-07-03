import shared
import SwiftUI

extension View {
    func registerOtpLoginStep2() -> some View {
        navigationDestination(for: OtpLoginStep2Screen.Destination.self) {
            OtpLoginStep2Screen(selectAccount: $0.identity, selectMethod: $0.type)
        }
    }
}

struct OtpLoginStep2Screen: View {
    struct Destination: Hashable {
        let type: AccountSelection
        let identity: String
    }

    let selectAccount: String
    let selectMethod: AccountSelection

    @StateObject private var viewModel: OtpLoginStep2 = .init()
    @Environment(\.handleError) private var handleError
    @Environment(\.showToast) private var showToast
    @Environment(\.navigator) var navigator
    @EnvironmentObject var vm: MmsViewModel
    @State private var alertConfirmLeaving: Bool = false
    @State private var otpCode = ""

    var body: some View {
        LandingViewScaffold(
            navItem: .close { alertConfirmLeaving = true },
            items: [.cs()]
        ) {
            OtpLoginStep2View(
                state: viewModel.state,
                otpCode: $otpCode,
                isOtpValid: { viewModel.isOtpValid(otp: $0) },
                onVerifyClicked: { otp in viewModel.verifyOtpLogin(otpCode: otp) },
                onClickResend: { viewModel.resendOtp() },
                selectAccount: selectAccount,
                selectMethod: selectMethod,
            )
            .onChange(of: otpCode) { _, _ in
                viewModel.clearError()
            }
            .mmsDialog(
                isPresented: alertConfirmLeaving,
                title: "common_confirm_leaving_title",
                content: "common_tip_content_unfinished",
                leftAction: .init(text: "common_cancel", onTrigger: {
                    alertConfirmLeaving = false
                }),
                rightAction: .init(text: "common_confirm", onTrigger: {
                    alertConfirmLeaving = false
                    navigator.popToRoot()
                })
            )
            .onConsume(viewModel, handleError) { event in
                switch event {
                case let .verified(locale, _):
                    withAnimation {
                        vm.login(playerLocale: locale)
                    }

                case .exceedResendLimit, .fatalError:
                    navigator.append(
                        ErrorPage.Destination(
                            title: "common_security_error",
                            message: "common_warning_rapid_operation",
                            button: "common_back",
                            backAction: { navigator.popToRoot() }
                        )
                    )

                case .resendSuccess:
                    showToast(.init(text: "common_otp_send_success", type: .success))
                }
            }
        }
    }
}

private struct OtpLoginStep2View: View {
    let state: OtpLoginStep2.State
    @Binding var otpCode: String
    let isOtpValid: (String) -> Bool
    let onVerifyClicked: (String) -> Void
    let onClickResend: () -> Void
    let selectAccount: String
    let selectMethod: AccountSelection
    var body: some View {
        VStack {
            Group {
                Text("login_by_otp_step_2_title")
                Text(selectMethod == .mobile ? "login_by_otp_step_2_mobile_description" : "login_by_otp_step_2_email_description")
                    .font(.system(size: 24, weight: .semibold))
                Spacer().fixed(12)
                Text(selectMethod == .mobile ?"common_otp_sent_content_mobile" : "common_otp_sent_content_email")
                Text(selectAccount)
            }
            .font(.system(size: 14, weight: .medium))
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)

            Spacer().fixed(30)

            if let error = state.verifyError {
                ErrorAlert(LocalizedStringKey(error))
            }
            TextField("OTP", text: $otpCode)

            Spacer().fixed(40)

            Button(
                action: {
                    onVerifyClicked(otpCode)
                },
                label: {
                    HStack(spacing: 0) {
                        Text("common_verify")
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                }
            )
            .buttonStyle(.fill)
            .disabled(!isOtpValid(otpCode) || state.isProcessing)

            Spacer().fixed(24)

            ResendHint(accountType: selectMethod, onResend: onClickResend)
        }
        .padding(.horizontal, 30)
    }
}

private struct ResendHint: View {
    let accountType: AccountSelection
    let onResend: () -> Void
    @State var countDown: Duration = .seconds(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        (
            Text("common_otp_resend_tips \(countDown.toMinuteSecondString())")
                + Text(" ")
                + Text("common_resendotp_link")
        )
        .tint(countDown == .zero ? .primaryDefault : Color(uiColor: .primaryDefault.withAlphaComponent(0.5)))
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .font(.system(size: 14, weight: .regular,))
        .environment(\.openURL, OpenURLAction { _ in
            if countDown == .zero {
                countDown = .seconds(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)
                startTimer()
                onResend()
            }
            return .handled
        })
        .onReceive(timer) { _ in
            if countDown > .zero {
                countDown -= .seconds(1)
            } else {
                countDown = .zero
                stopTimer()
            }
        }

        if accountType == .email {
            Text("common_email_spam_check")
                .font(.system(size: 14))
                .frame(maxWidth: .infinity)
        }
    }

    func stopTimer() {
        timer.upstream.connect().cancel()
    }

    func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    }
}

#Preview {
    OtpLoginStep2View(
        state: .init(),
        otpCode: .constant("1234"),
        isOtpValid: { _ in false },
        onVerifyClicked: { _ in },
        onClickResend: {},
        selectAccount: "test@test.com",
        selectMethod: .email
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
