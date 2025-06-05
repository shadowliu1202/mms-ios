import Foundation
import shared
import SwiftUI

extension View {
    func resetPasswordDestination() -> some View {
        navigationDestination(for: ResetPasswordStep1Route.Destination.self) { _ in
            ResetPasswordStep1Route()
                .resetPasswordStep2Destination()
                .resetPasswordStep3Destination()
        }
    }
}

struct ResetPasswordStep1Route: View {
    struct Destination: Hashable {}
    @StateObject private var viewModel = ResetPasswordStep1()

    var body: some View {
        ResetPasswordStep1View(viewModel: viewModel)
    }
}

struct ResetPasswordStep1View: View {
    @Environment(\.navigator) private var navigator
    @Environment(\.dismiss) var dismiss
    @Environment(\.showToast) var showToast

    @AppStorage("lockUntil") private(set) var lockUntil: Date = .distantPast
    @AppStorage("retryCount") private(set) var retryCount: Int = 0
    @ObservedObject var viewModel: ResetPasswordStep1

    @State private var isExceedLimitDialogType: AccountSelection? = nil
    @State var mobileErrorMessageKey: LocalizedStringKey? = nil
    @State var emailErrorMessageKey: LocalizedStringKey? = nil

    var body: some View {
        Content(
            locale: viewModel.locale,
            selectedMethod: $viewModel.accountType,
            emailError: $emailErrorMessageKey,
            mobileError: $mobileErrorMessageKey,
            lockUntil: lockUntil,
            otpStatus: viewModel.otpStatus,
            requestResetPassword: viewModel.requestPasswordReset
        )
        .disabled(viewModel.isProcessing)
        .mmsDialog(
            isPresented: isExceedLimitDialogType != nil,
            title: "common_tip_title_warm",
            content: viewModel.accountType == .mobile ? "common_sms_otp_exeed_send_limit" : "common_email_otp_exeed_send_limit",
            confirmAction: .init(
                text: "common_confirm",
                onTrigger: {
                    isExceedLimitDialogType = nil
                    dismiss()
                }
            )
        )
        .onConsume({ _ in }, viewModel) { event in
            switch event {
            case let .exceedResendLimit(selectMethod):
                isExceedLimitDialogType = selectMethod
            case let .moveToNextStep(type, identity):
                retryCount = 0
                lockUntil = .distantPast
                showToast(toastItem: .init(text: "common_otp_send_success", type: .success))
                navigator.append(ResetPasswordStep2Route.Destination(type: type, identity: identity))
            case let .verifyError(accountType):
                retryCount += 1
                let message: LocalizedStringKey
                if retryCount >= ResetPasswordStep1.RetryLimit {
                    message = "common_error_try_later"
                    lockUntil = Date().addingTimeInterval(ResetPasswordStep1.RetryCountDownTime)
                } else {
                    message = switch accountType {
                    case .mobile:
                        "common_error_phone_verify"
                    case .email:
                        "common_error_email_verify"
                    }
                }
                switch accountType {
                case .mobile:
                    mobileErrorMessageKey = message
                case .email:
                    emailErrorMessageKey = message
                }
            }
        }
    }
}

private struct Content: View {
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    @State private var countDownSecond: Duration = .zero
    let locale: SupportLocale
    @Binding var selectedMethod: AccountSelection
    @Binding var emailError: LocalizedStringKey?
    @Binding var mobileError: LocalizedStringKey?
    let lockUntil: Date
    let otpStatus: Portal.OtpStatus
    let requestResetPassword: (AccountSelection, String) -> Void

    var body: some View {
        LandingViewScaffold(items: [.cs()], scrollable: false) {
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    Text("login_resetpassword_step1_title_1")
                        .font(.system(size: 14, weight: .medium))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("login_resetpassword_step1_title_2")
                        .font(.system(size: 24, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer().frame(height: 30)
                    Picker("", selection: $selectedMethod) {
                        ForEach(AccountSelection.allCases) { type in
                            switch type {
                            case .mobile:
                                Text("common_mobile")
                            case .email:
                                Text("common_email")
                            }
                        }
                    }
                    .pickerStyle(.segmented)
                    Spacer().frame(height: 12)
                }
                .padding(.horizontal, 30)

                TabView(selection: $selectedMethod) {
                    ForEach(AccountSelection.allCases) { type in
                        switch type {
                        case .mobile:
                            phoneForm()
                                .tag("mobile")
                        case .email:
                            emailForm()
                                .tag("email")
                        }
                    }
                }
                .tag("tabView")
                .tabViewStyle(.page(indexDisplayMode: .never))
                .ignoresSafeArea(.container, edges: .bottom)
            }
            .onReceive(timer) { _ in
                let duration = getRemainSeconds(by: lockUntil)
                if duration <= .zero {
                    countDownSecond = .zero
                    stopTimer()
                } else {
                    countDownSecond = duration
                }
            }
            .onAppear { countDownSecond = getRemainSeconds(by: lockUntil) }
            .onChange(of: lockUntil) {
                countDownSecond = getRemainSeconds(by: lockUntil)
                startTimer()
            }
        }
    }

    @ViewBuilder
    private func phoneForm() -> some View {
        if otpStatus.isSmsActive {
            AccountInputFormPage(
                locale: locale,
                accountType: .mobile,
                errorMsg: $mobileError,
                lockSeconds: countDownSecond,
                submit: requestResetPassword
            )
        } else {
            maintenanceView("login_resetpassword_step1_sms_inactive")
        }
    }

    @ViewBuilder
    private func emailForm() -> some View {
        if otpStatus.isMailActive {
            AccountInputFormPage(
                locale: locale,
                accountType: .email,
                errorMsg: $emailError,
                lockSeconds: countDownSecond,
                submit: requestResetPassword
            )
        } else {
            maintenanceView("login_resetpassword_step1_email_inactive")
        }
    }

    private func stopTimer() {
        timer.upstream.connect().cancel()
    }

    private func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    }

    private func getRemainSeconds(by date: Date) -> Duration {
        let countDownSeconds = Int(ceil(date.timeIntervalSince1970 - Date().timeIntervalSince1970))
        return if countDownSeconds <= 0 { .zero } else { .seconds(countDownSeconds) }
    }
}

private extension Content {
    @ViewBuilder
    private func maintenanceView(_ key: LocalizedStringKey) -> some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 40)
            Image(.serviceUnavailable)
            Text(key)
                .font(.system(size: 14, weight: .regular))
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.horizontal, 30)
    }
}

struct ResetPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        Content(
            locale: Vietnam(),
            selectedMethod: .constant(.mobile),
            emailError: .constant(nil),
            mobileError: .constant(nil),
            lockUntil: .distantPast,
            otpStatus: .init(isMailActive: true, isSmsActive: true),
            requestResetPassword: { _, _ in }
        )
    }
}

struct ResetPasswordViewInactive_Previews: PreviewProvider {
    static var previews: some View {
        Content(
            locale: Vietnam(),
            selectedMethod: .constant(.mobile),
            emailError: .constant(nil),
            mobileError: .constant(nil),
            lockUntil: .distantPast,
            otpStatus: .init(isMailActive: false, isSmsActive: false),
            requestResetPassword: { _, _ in }
        )
    }
}
