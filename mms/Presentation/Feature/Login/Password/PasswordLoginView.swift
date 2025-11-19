import SwiftUI

struct PasswordLoginView: View {
    enum LoginError: Identifiable {
        case incorrectIdentityOrPassword
        case accountForbidden
        case tryLater

        var id: Int { hashValue }
    }

    @State private var model = PasswordLoginModel()
    @State var loginError: PasswordLoginView.LoginError? = nil
    @Environment(\.dismiss) var dismiss
    @Environment(\.handleError) var handleError

    let onNavToOtpLogin: () -> Void
    let onNavToForgetPassword: () -> Void

    var body: some View {
        PasswordLoginContent(
            loginError: $loginError,
            isCaptchaShown: model.isCaptchaShown,
            lockUntil: model.lockUntil,
            onLogin: model.login,
            onNavToOtpLogin: { onNavToOtpLogin() },
            onNavToForgetPassword: { onNavToForgetPassword() },
            onDismiss: { dismiss() }
        )
        .task { model.initialize() }
        .onConsume(model, handleError) { event in
            switch event {
            case .invalidAccount:
                loginError = .incorrectIdentityOrPassword
            case .accountForbidden:
                loginError = .accountForbidden
            case .loginLocked:
                loginError = .tryLater
            case .success:
                dismiss()
            }
        }
    }
}

private struct PasswordLoginContent: View {
    private enum Fields: Hashable {
        case identity, password, verificationCode
    }

    @FocusState private var focusState: Fields?

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().prepend(Date())

    @State private var identity: String = ""
    @State private var isPasswordVisible: Bool = false
    @State private var password: String = ""
    @State private var captcha: String? = ""
    @State private var countDownSecond: Duration = .zero

    @Binding var loginError: PasswordLoginView.LoginError?
    let isCaptchaShown: Bool
    let lockUntil: Date?
    let onLogin: (String, String, String?) -> Void
    let onNavToOtpLogin: () -> Void
    let onNavToForgetPassword: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 0) {
                Image(.login)
                Spacer().height(16)
                Text("Login")
                    .themeFont(.title2)
                    .bold()
                Spacer().height(24)

                TextField("", text: $identity)
                    .textContentType(.username)
                    .focused($focusState, equals: .identity)
                    .submitLabel(.next)
                    .onSubmit { focusState = .password }
                    .textFieldStyle(
                        OutlinedTextFieldStyle(
                            title: "Phone or Email",
                            text: identity,
                            hasError: false
                        )
                    )
                    .mmsPopover(item: $loginError) { item in
                        let text: LocalizedStringKey = switch item {
                        case .incorrectIdentityOrPassword:
                            "Incorrect Username or Password."
                        case .accountForbidden:
                            "For security reasons, your account has been frozen. Please contact Customer Service for assistance."
                        case .tryLater:
                            "You have entered the incorrect password multiple times. For security reasons you may log in into your account after a couple of minutes. Please try again later."
                        }
                        Group { Text(text) }
                            .presentationBackground(.themeColor(for: .statusWarning))
                            .foregroundStyle(.themeColor(for: .onStatusWarning))
                    }
                    .textFieldPopover(
                        shouldDisplayHint: true,
                        textContent: identity,
                        backgroundColor: identity.isEmpty ? .themeColor(for: .statusFailed) : .themeColor(for: .hintBackground),
                        hintContent: {
                            Group {
                                if identity.isEmpty {
                                    Text("Mobile number exclude +63 or 0 (e.g., 9876543210), this field is required.")
                                } else {
                                    Text("Mobile number exclude +63 or 0 (e.g., 9876543210).")
                                }
                            }
                            .padding()
                            .lineLimit(2, reservesSpace: true)
                            .foregroundStyle(identity.isEmpty ? .themeColor(for: .onStatusFailed) : .themeColor(for: .textPrimary))
                            .themeFont(.body)
                        }
                    )

                Spacer().height(16)
                Group {
                    if isPasswordVisible {
                        TextField("", text: $password)
                    } else {
                        SecureField("", text: $password)
                    }
                }
                .textContentType(.password)
                .focused($focusState, equals: .password)
                .submitLabel(isCaptchaShown ? .next : .done)
                .onSubmit {
                    focusState = isCaptchaShown ? .verificationCode : nil
                    if isSubmitEnabled() { onLogin(identity, password, captcha) }
                }
                .textFieldStyle(
                    OutlinedTextFieldStyle(
                        title: "Password",
                        text: password,
                        hasError: false,
                        trailingView: Button {
                            withAnimation {
                                isPasswordVisible.toggle()
                            }
                        } label: {
                            Image(isPasswordVisible ? .eyeOpen : .eyeClose)
                                .renderingMode(.template)
                                .foregroundStyle(.themeColor(for: .textPrimary))
                        }
                    )
                )

                Spacer().height(16)

                if isCaptchaShown {
                    TextField("", text: $captcha ?? "")
                        .textContentType(.oneTimeCode)
                        .focused($focusState, equals: .verificationCode)
                        .submitLabel(.done)
                        .onSubmit {
                            focusState = nil
                            if isSubmitEnabled() { onLogin(identity, password, captcha) }
                        }
                        .textFieldStyle(
                            OutlinedTextFieldStyle(
                                title: "Verification Code",
                                text: password,
                                hasError: false
                            )
                        )
                        .textFieldPopover(
                            shouldDisplayHint: true,
                            textContent: captcha,
                            backgroundColor: .themeColor(for: .hintBackground),
                            hintContent: {
                                Text(
                                    "You have entered the incorrect Password multiple times. You now need to enter the Verification Code to log in."
                                )
                                .padding()
                                .lineLimit(3, reservesSpace: true)
                                .foregroundStyle(.themeColor(for: .textPrimary))
                                .themeFont(.body)
                            }
                        )
                    Spacer().height(16)

                    AsyncImage(url: URL(string: "https://2captcha.com/dist/web/assets/captcha-rn1S3orp.jpg")!)

                    Spacer().height(16)

                    Button {} label: {
                        Text("Unable to read the code? Request New Verification Code")
                            .themeFont(.body)
                            .bold()
                    }

                    Spacer().height(16)
                }

                Button { onLogin(identity, password, captcha) }
                    label: {
                        Text(countDownSecond > .zero ? "Login (\(countDownSecond.components.seconds))" : "Login")
                            .themeFont(.title3)
                            .bold()
                            .padding(12)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.gradient())
                    .disabled(!isSubmitEnabled())

                Spacer().height(16)

                Button { onNavToOtpLogin() } label: {
                    Text("OTP Login")
                        .themeFont(.body)
                        .bold()
                        .padding(4)
                        .foregroundStyle(.themeColor(for: .primary))
                }

                Spacer().height(16)

                Button { onNavToForgetPassword() } label: {
                    Text("Forget Password")
                        .themeFont(.body)
                        .bold()
                        .padding(4)
                        .foregroundStyle(.themeColor(for: .primary))
                }
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(32)

            NavigationButton(imageResource: .close) { onDismiss() }
                .padding(12)
        }
        .onReceive(timer) { _ in
            let duration = getRemainSeconds(by: lockUntil)
            if duration <= .zero { countDownSecond = .zero } else { countDownSecond = duration }
        }
        .onAppear { countDownSecond = getRemainSeconds(by: lockUntil) }
        .onChange(of: lockUntil) { countDownSecond = getRemainSeconds(by: lockUntil) }
    }

    private func getRemainSeconds(by date: Date?) -> Duration {
        guard let date else { return .zero }
        let countDownSeconds = Int(ceil(date.timeIntervalSince1970 - Date().timeIntervalSince1970))
        return if countDownSeconds <= 0 { .zero } else { .seconds(countDownSeconds) }
    }

    private func isSubmitEnabled() -> Bool {
        !identity.isEmpty && !password.isEmpty && (!isCaptchaShown || (captcha != nil && !captcha!.isEmpty))
    }
}

#Preview {
    Text("Preview")
        .adaptiveSheet(isPresented: .constant(true)) {
            PasswordLoginContent(
                loginError: .constant(nil),
                isCaptchaShown: false,
                lockUntil: .distantPast,
                onLogin: { _, _, _ in },
                onNavToOtpLogin: {},
                onNavToForgetPassword: {},
                onDismiss: {}
            )
            .presentationCornerRadius(24)
        }
        .environment(\.theme, .default)
}
