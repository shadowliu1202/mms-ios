import SwiftUI

struct OtpLoginView: View {
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError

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
                showToast(.init(text: "Verification Code Sent"))
                navToVerification(identity)
            case .underMaintenance:
                showServiceUnavailable = true
            }
        }
        .alert("Notice", isPresented: $showEmailLimitReached) {
            Button("OK") {}
        } message: {
            Text("This Email has reached the Sending Limit. Please try again at 08:00 the next day.")
        }
        .alert("Notice", isPresented: $showMobileLimitReached) {
            Button("OK") {}
        } message: {
            Text("This Mobile Number has reached the Sending Limit. Please try again at 08:00 the next day.")
        }
        .alert("Notice", isPresented: $showServiceUnavailable) {
            Button("OK") {}
        } message: {
            Text("The service is currently unavailable. Please try again later.")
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
                Text("Login")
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
                            title: "Phone or Email",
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

                Button {
                    isFocused = false
                    onLogin(identity)
                }
                label: {
                    Text("Login")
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
            .presentationCornerRadius(24)
        }
        .environment(\.theme, .default)
}
