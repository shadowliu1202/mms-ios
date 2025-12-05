import Foundation
import shared
import SwiftUI

extension View {
    func newEmailDestination() -> some View {
        navigationDestination(for: NewEmailConfirmationView.Destination.self) { destination in
            NewEmailConfirmationView(hasOldEmail: destination.hasOldEmail)
        }
    }
}

struct NewEmailConfirmationView: View {
    struct Destination: Hashable {
        let hasOldEmail: Bool
    }

    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @Environment(\.dismiss) var dismiss
    @Environment(\.navigator) var navigator
    @Environment(\.configuration) var config
    @Environment(MmsViewModel.self) var vm

    @State private var model = NewEmailConfirmationModel()
    @State private var email: String? = nil
    @State private var isVerificationShow: Bool = false
    @State private var showEmailLimitReached: Bool = false
    @State private var showServiceUnavailable: Bool = false

    let hasOldEmail: Bool

    var body: some View {
        NewEmailVerificationContent(
            email: $email,
            showAccountTakenHint: .constant(false),
            onBack: { dismiss() },
            onSubmit: { model.validate(email: $0) },
        )
        .onConsume(model, handleError) { event in
            switch event {
            case .emailSendLimitExceeded:
                showEmailLimitReached = true
            case .success:
                showToast(
                    .init(
                        image: .key,
                        content: "common_otp_send_success",
                        type: .general,
                        position: .center
                    )
                )
                isVerificationShow = true
            case .underMaintenance:
                showServiceUnavailable = true
            }
        }
        .adaptiveSheet(isPresented: $isVerificationShow) {
            NewEmailVerificationView(
                identity: email!,
                onClose: { isVerificationShow = false },
                onFailed: {
                    navigator.append(
                        ResultView.Destination(
                            image: .failure,
                            title: "common_security_error",
                            message: "common_warning_rapid_operation",
                            action: { navigator.popBack(hasOldEmail ? 3 : 2) }
                        )
                    )
                    isVerificationShow = false
                },
                onVerified: {
                    navigator.append(
                        ResultView.Destination(
                            image: .success,
                            title: "accinfo_setup_success_title",
                            message: "accinfo_setup_success_content",
                            action: { navigator.popBack(hasOldEmail ? 3 : 2) }
                        )
                    )
                    isVerificationShow = false
                }
            )
            .interactiveDismissDisabled()
        }
        .alert("common_kindly_remind", isPresented: $showEmailLimitReached) {
            Button("common_ok") {}
        } message: {
            Text("common_email_send_limit \(config.timeZone.offsetFromMidnight())")
        }
        .alert("common_kindly_remind", isPresented: $showServiceUnavailable) {
            Button("common_ok") {}
        } message: {
            Text("common_service_unavailable_try_again")
        }
    }
}

private enum EmailVerification {
    case empty, formatError, valid
}

private struct NewEmailVerificationContent: View {
    @Binding var email: String?
    @State var emailVerification: Account.VerifyResult?
    @Binding var showAccountTakenHint: Bool
    let onBack: () -> Void
    let onSubmit: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(.email)

                Spacer().frame(height: 12)

                Text("accinfo_setup_email")
                    .themeFont(.title)
                    .bold()

                Spacer().frame(height: 8)

                Text("accinfo_setup_email_content")
                    .multilineTextAlignment(.center)
                    .themeFont(.body)

                Spacer().frame(height: 32)

                TextField("", text: $email ?? "")
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .submitLabel(.done)
                    .onSubmit { if isSubmitEnabled() { onSubmit(email!) } }
                    .textFieldStyle(
                        OutlinedTextFieldStyle(
                            title: "common_email",
                            text: email,
                            hasError: false
                        )
                    )
                    .onChange(of: email) {
                        if let email {
                            emailVerification = Account.EmailCompanion().verify(email: email)
                        } else {
                            emailVerification = nil
                        }
                    }
                    .textFieldPopover(
                        shouldDisplayHint: emailVerification != nil && emailVerification != Account.VerifyResult.none,
                        textContent: email,
                        backgroundColor: .themeColor(for: .statusFailed),
                        hintContent: {
                            Group {
                                switch emailVerification {
                                case .empty:
                                    Text("common_required")
                                case .invalidFormat:
                                    Text("accinfo_input_incorrect_email")
                                case .some(.none), nil:
                                    EmptyView()
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .foregroundStyle(.themeColor(for: .onStatusFailed))
                        }
                    )
                    .mmsPopover(isPresented: $showAccountTakenHint) {
                        Group { Text("accinfo_email_already_exist") }
                            .presentationBackground(.themeColor(for: .statusWarning))
                            .foregroundStyle(.themeColor(for: .onStatusWarning))
                    }

                Spacer().frame(height: 24)
                Button { onSubmit(email!) }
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
            .padding(.horizontal, 32)
        }
        .topBar(
            leadingView: { NavigationButton(imageResource: .chevronLeft) { onBack() } },
            trailingView: { MenuBalanceView() }
        )
    }

    private func isSubmitEnabled() -> Bool {
        emailVerification == .some(.none)
    }
}

#Preview {
    NewEmailVerificationContent(
        email: .constant(""),
        showAccountTakenHint: .constant(false),
        onBack: {},
        onSubmit: { _ in }
    )
    .environment(\.theme, .default)
}
