import SwiftUI

extension View {
    func forgetPasswordDestination() -> some View {
        navigationDestination(for: ForgetPasswordRequestView.Destination.self) { _ in
            ForgetPasswordRequestView()
                .forgetPasswordNewPasswordDestination()
        }
    }
}

struct ForgetPasswordRequestView: View {
    struct Destination: Hashable {}
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @Environment(\.dismiss) var dismiss
    @Environment(\.navigator) var navigator
    @Environment(\.configuration) var config

    @State private var model = ForgetPasswordRequestModel()
    @State private var showEmailLimitReached: Bool = false
    @State private var showMobileLimitReached: Bool = false
    @State private var showServiceUnavailable: Bool = false
    @State private var verifyingIdentity: String? = nil

    var body: some View {
        ForgetPasswordRequestContent(
            onLogin: model.requestOtp,
            onBack: { dismiss() }
        )
        .onConsume(model, handleError) { event in
            switch event {
            case .emailSendLimitExceeded:
                showEmailLimitReached = true
            case .mobileSendLimitExceeded:
                showMobileLimitReached = true
            case let .success(identity):
                showToast(
                    .init(
                        image: .key,
                        content: "common_otp_send_success",
                        type: .general,
                        position: .center
                    )
                )
                verifyingIdentity = identity
            case .underMaintenance:
                showServiceUnavailable = true
            }
        }
        .adaptiveSheet(isPresented: Binding(get: { verifyingIdentity != nil }, set: { _ in verifyingIdentity = nil })) {
            ForgetPasswordVerificationView(
                identity: verifyingIdentity!,
                onClose: { verifyingIdentity = nil },
                onFailed: {
                    navigator.append(
                        ResultView.Destination(
                            image: .failure,
                            title: "common_security_error",
                            message: "common_warning_rapid_operation",
                            action: { navigator.popToRoot() }
                        )
                    )
                    verifyingIdentity = nil
                },
                onVerified: {
                    navigator.append(ForgetPasswordNewPasswordView.Destination())
                    verifyingIdentity = nil
                }
            )
            .interactiveDismissDisabled()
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
        .alert("common_kindly_remind", isPresented: $showServiceUnavailable) {
            Button("common_ok") {}
        } message: {
            Text("common_service_unavailable_try_again")
        }
    }
}

private struct ForgetPasswordRequestContent: View {
    @FocusState var isFocused: Bool
    @State private var identity: String = ""

    let onLogin: (String) -> Void
    let onBack: () -> Void

    var body: some View {
        Scaffold {
            VStack(spacing: 0) {
                Image(.forgetPassword)
                Spacer().height(12)
                Text("accinfo_forget_password")
                    .themeFont(.title2)
                    .bold()
                Spacer().height(32)

                TextField("", text: $identity)
                    .focused($isFocused)
                    .textContentType(.username)
                    .submitLabel(.done)
                    .onSubmit {}
                    .textFieldStyle(
                        OutlinedTextFieldStyle(
                            title: "login_phone_or_email",
                            text: identity,
                            hasError: false
                        )
                    )
                    .textFieldPopover(
                        shouldDisplayHint: true,
                        textContent: identity,
                        backgroundColor: identity.isEmpty ? .themeColor(for: .statusFailed) : .themeColor(for: .hintBackground),
                        hintContent: {
                            Group {
                                if identity.isEmpty {
                                    Text("login_log_005")
                                } else {
                                    Text("login_account_hint")
                                }
                            }
                            .padding()
                            .lineLimit(2, reservesSpace: true)
                            .foregroundStyle(identity.isEmpty ? .themeColor(for: .onStatusFailed) : .themeColor(for: .textPrimary))
                            .themeFont(.body)
                        }
                    )

                Spacer().height(16)

                Button {
                    isFocused = false
                    onLogin(identity)
                }
                label: {
                    Text("common_continue")
                        .themeFont(.title3)
                        .bold()
                        .padding(12)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.gradient())
                .disabled(!isSubmitEnabled())
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(.horizontal, 32)
        }
        .topBar(leadingView: {
            NavigationButton(imageResource: .chevronLeft) { onBack() }
        })
    }

    func isSubmitEnabled() -> Bool {
        !identity.isEmpty
    }
}

#Preview {
    ForgetPasswordRequestContent(
        onLogin: { _ in },
        onBack: {}
    )
    .environment(\.theme, .default)
}
