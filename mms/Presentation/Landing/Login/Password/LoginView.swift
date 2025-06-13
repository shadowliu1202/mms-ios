import Factory
import shared
import SwiftUI

struct LoginView: View {
    @Binding var state: LoginViewModel.State
    @State var captchaToken: Bool = .init(false)
    var onLoginClicked: () -> Void = {}
    var onResetPasswordClicked: () -> Void = {}
    var onOtpLoginClicked: () -> Void = {}
    var body: some View {
        VStack(spacing: 0) {
            loginTitle()
            Spacer().frame(height: 30)
            if let error = state.loginError {
                if state.isCaptchaEnabled {
                    ErrorAlert("login_invalid_username_password_captcha")
                } else {
                    ErrorAlert(.init(error.toString()))
                }
                Spacer().frame(height: 12)
            }
            LoginInputTextField(accountText: $state.account,
                                passwordText: $state.password)
            Spacer().frame(height: 12)
            rememberMe()
            captcha().visibility(state.isCaptchaEnabled ? .visible : .gone)
            Spacer().frame(height: 40)
            LoginButton(initCountDown: $state.countDownSecond, isEnable: state.isAllowLogin, onLoginClicked: onLoginClicked)
            Spacer().frame(height: 24)
            resetPassword {}
            Spacer().frame(height: 30)
            or()
            Spacer().frame(height: 30)
            otpLoginButton()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 30)
    }
}

#Preview {
    var supportLocale: SupportLocale = China.shared
    LoginView(state: .constant(.init(loginError: .Failed1to5Exception(isLocked: false))))
        .environmentObject(MmsViewModel())
        .environment(\.theme, .default)
        .preferredColorScheme(.dark)
}

private extension LoginView {
    @ViewBuilder
    private func loginTitle() -> some View {
        Text("common_login").font(.system(size: 24, weight: .semibold))
    }

    @ViewBuilder
    private func rememberMe() -> some View {
        HStack(spacing: 4) {
            if state.isRememberMe {
                Image("isRememberMe")
            } else {
                Circle()
                    .strokeBorder(.textPrimary, lineWidth: 1.5)
                    .frame(width: 22, height: 22)
                    .padding(1)
            }
            Text("login_account_remember_me")
                .font(.system(size: 12))
            Spacer()
        }
        .onTapGesture { state.isRememberMe.toggle() }
        .accessibility(identifier: "rememberMeToggle")
    }

    @ViewBuilder
    private func captcha() -> some View {
        Group {
            Spacer().frame(height: 30)
            VStack(spacing: 12) {
                ErrorAlert("login_enter_captcha_to_prceed")
                MmsTextField(
                    value: $state.captchaText ?? "",
                    label: "login_captcha",
                    error: state.captchaText?.emptyError(),
                )
                .keyboardType(.namePhonePad)
                AsyncImage(url: URL(string: state.captchaUrl ?? "")) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 80, height: 32)
                .id(captchaToken)

                Text("login_captcha_new")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.primaryDefault)
                    .onTapGesture { captchaToken.toggle() }
            }
        }
        .accessibilityIdentifier("captcha")
    }

    @ViewBuilder
    func resetPassword(onResetPassword: @escaping () -> Void) -> some View {
        VStack(content: {
            (
                Text("login_tips_1")
                    + Text(" ")
                    + Text("login_tips_1_highlight_link")
            )
            .tint(.primaryDefault)
            .environment(\.openURL, OpenURLAction { _ in
                onResetPasswordClicked()
                return .handled
            })
            .font(.system(size: 14))
        })
    }

    @ViewBuilder
    func or() -> some View {
        HStack {
            Separator()
            Text("common_or")
                .font(.system(size: 14))
                .padding(.horizontal, 30)
            Separator()
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func otpLoginButton() -> some View {
        Button(
            action: onOtpLoginClicked,
            label: {
                Text("login_by_otp")
                    .foregroundColor(.primaryDefault)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(
                        RoundedRectangle(cornerRadius: 8).stroke(.textPrimary, lineWidth: 0.5)
                    )
            }
        )
    }
}

private struct LoginButton: View {
    @Binding var initCountDown: Int?
    let isEnable: Bool
    var onLoginClicked: () -> Void = {}
    @State private var countDown: Duration = .seconds(0)
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        Button(
            action: onLoginClicked,
            label: {
                HStack(spacing: 0) {
                    Text("common_login")
                    Text("(\(countDown.toMinuteSecondString()))")
                        .visibility(countDown == .zero ? .gone : .visible)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 48)
            }
        )
        .buttonStyle(.fill)
        .disabled(!isEnable)
        .onReceive(timer) { _ in
            if countDown > .zero {
                countDown -= .seconds(1)
            } else {
                countDown = .zero
                stopTimer()
            }
        }
        .onChange(of: initCountDown) { _, newValue in
            countDown = .seconds(newValue ?? 0)
            if newValue != nil && newValue! > 0 {
                startTimer()
            } else {
                stopTimer()
            }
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
    LoginButton(initCountDown: .constant(20), isEnable: false) {}
        .preferredColorScheme(.dark)
}

private struct LoginInputTextField: View {
    @Binding var accountText: String?
    @Binding var passwordText: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            MmsTextField(
                value: $accountText ?? "",
                label: "login_account_identity",
                error: accountText?.emptyError()
            )
            .keyboardType(.emailAddress)
            .onReceive(accountText.publisher.collect()) {
                if let data = $0.last, !data.isEmpty {
                    accountText = String(data.prefix(Int(Account.Email.companion.MAX_LENGTH)))
                }
            }
            MmsTextField(
                value: $passwordText ?? "",
                label: "common_password",
                error: passwordText?.emptyError(),
                isSecureField: true
            )
        }
    }
}

private extension String {
    func emptyError() -> LocalizedStringKey? {
        if isEmpty { "common_field_must_fill" } else { nil }
    }
}

private extension LoginException {
    func toString() -> String {
        switch onEnum(of: self) {
        case .failed1to5Exception: "login_invalid_username_password"
        case .failed6to10Exception: "login_invalid_username_password"
        case .aboveVerifyLimitation: "login_invalid_lockdown"
        }
    }
}
