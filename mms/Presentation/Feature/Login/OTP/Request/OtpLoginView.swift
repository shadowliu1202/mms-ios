import SwiftUI

struct OtpLoginView: View {
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @Environment(\.configuration) var config

    @State private var model = OtpLoginModel()
    @State private var showEmailLimitReached: Bool = false
    @State private var showMobileLimitReached: Bool = false
    @State private var showServiceUnavailable: Bool = false

    let onBack: () -> Void
    let onDismiss: () -> Void
    let navToVerification: (String) -> Void

    var body: some View {
        OtpLoginContent(
            onLogin: model.requestOtp,
            onBack: { onBack() },
            onDismiss: { onDismiss() }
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
                navToVerification(identity)
            case .underMaintenance:
                showServiceUnavailable = true
            }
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

private struct OtpLoginContent: View {
    @FocusState var isFocused: Bool
    @State private var identity: String = ""

    let onLogin: (String) -> Void
    let onBack: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 0) {
                Image(.login)
                Spacer().height(16)
                Text("common_login")
                    .themeFont(.title2)
                    .bold()
                Spacer().height(24)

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
                    Text("common_login")
                        .themeFont(.title3)
                        .bold()
                        .padding(12)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.gradient())
                .disabled(!isSubmitEnabled())
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(32)

            HStack(spacing: 0) {
                NavigationButton(imageResource: .chevronLeft) { onBack() }
                Spacer()
                NavigationButton(imageResource: .close) { onDismiss() }
            }
            .padding(12)
        }
    }

    func isSubmitEnabled() -> Bool {
        !identity.isEmpty
    }
}

#Preview {
    Text("Preview")
        .adaptiveSheet(isPresented: .constant(true)) {
            OtpLoginContent(
                onLogin: { _ in },
                onBack: {},
                onDismiss: {}
            )
        }
        .environment(\.theme, .default)
}
