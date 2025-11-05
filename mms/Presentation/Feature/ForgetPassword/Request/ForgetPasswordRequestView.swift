import SwiftUI

extension View {
    func forgetPasswordDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: ForgetPasswordRequestView.Destination.self) { _ in
            ForgetPasswordRequestView()
                .forgetPasswordNewPasswordDestination()
                .resultDestination(isDrawerOpen: isDrawerOpen)
        }
    }
}

struct ForgetPasswordRequestView: View {
    struct Destination: Hashable {}
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @Environment(\.dismiss) var dismiss
    @Environment(\.navigator) var navigator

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
                showToast(.init(text: "Verification Code Sent"))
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
                            title: "Security Verification Failed",
                            message: "Your attempt frequency is too much and you have not entered the correct information."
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
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(24)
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
                Text("Forget Password")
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
                    Text("Continue")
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
