import Foundation
import shared
import SwiftUI

extension View {
    func oldEmailDestination() -> some View {
        navigationDestination(for: OldEmailConfirmationView.Destination.self) { destination in
            OldEmailConfirmationView(email: destination.email)
        }
    }
}

struct OldEmailConfirmationView: View {
    struct Destination: Hashable {
        let email: String
    }

    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @Environment(\.dismiss) var dismiss
    @Environment(\.navigator) var navigator
    @Environment(\.configuration) var config
    
    @State private var model = OldEmailConfirmationModel()
    @State private var isVerificationShow: Bool = false
    @State private var showEmailLimitReached: Bool = false
    @State private var showServiceUnavailable: Bool = false

    let email: String

    var body: some View {
        OldEmailVerificationContent(
            email: email,
            onBack: { dismiss() },
            onSubmit: { model.validate() },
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
            OldEmailVerificationView(
                identity: email,
                onClose: { isVerificationShow = false },
                onFailed: {
                    navigator.append(
                        ResultView.Destination(
                            image: .failure,
                            title: "common_security_error",
                            message: "common_warning_rapid_operation",
                            action: { navigator.popToRoot() }
                        )
                    )
                    isVerificationShow = false
                },
                onVerified: {
                    navigator.append(NewEmailConfirmationView.Destination(hasOldEmail: true))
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

private struct OldEmailVerificationContent: View {
    let email: String
    let onBack: () -> Void
    let onSubmit: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(.email)

                Spacer().frame(height: 12)

                Text("accinfo_security_verification")
                    .themeFont(.title)
                    .bold()
                Spacer().frame(height: 32)

                Text("accinfo_setup_new_email_send_verification")
                    .multilineTextAlignment(.center)
                    .themeFont(.body)

                Spacer().frame(height: 8)

                Text(email)
                    .themeFont(.body)
                    .bold()

                Spacer().frame(height: 24)
                Button { onSubmit() }
                    label: {
                        Text("common_continue")
                            .themeFont(.title3)
                            .bold()
                            .padding(12)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.gradient())
            }
            .padding(.horizontal, 32)
        }
        .topBar(
            leadingView: { NavigationButton(imageResource: .chevronLeft) { onBack() } },
            trailingView: { MenuBalanceView() }
        )
    }
}

#Preview {
    OldEmailVerificationContent(
        email: "aaa@sdfads.adf",
        onBack: {},
        onSubmit: {}
    )
    .environment(\.theme, .default)
}
