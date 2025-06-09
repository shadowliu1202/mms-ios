import Foundation
import SwiftUI

extension View {
    func resetPasswordStep3Destination() -> some View {
        navigationDestination(
            for: ResetPasswordStep3Route.Destination.self,
            destination: { _ in ResetPasswordStep3Route() }
        )
    }
}

struct ResetPasswordStep3Route: View {
    struct Destination: Hashable {}
    @State var resetPassword = ResetPassword()

    var body: some View {
        ResetPasswordStep3View(resetPassword: resetPassword)
    }
}

struct ResetPasswordStep3View: View {
    @State private var isExitDialogShown = false
    @Bindable var resetPassword: ResetPassword

    @Environment(\.showToast) var showToast
    @Environment(\.navigator) var navigator

    var body: some View {
        Content(
            password: $resetPassword.password,
            confirmPassword: $resetPassword.confirmPassword,
            passwordVerification: resetPassword.verification,
            onResetPassword: { resetPassword.reset(password: $0) },
            onConfirmPopBack: { isExitDialogShown = true }
        )
        .onConsume({ _ in }, resetPassword) { event in
            switch event {
            case .resetSuccess:
                showToast(toastItem: .init(text: "login_resetpassword_success", type: .success))
                navigator.popToRoot()
            case .navToError:
                navigator.append(
                    ErrorPage.Destination(
                        title: "login_resetpassword_fail_title",
                        message: nil,
                        button: "common_back",
                        backAction: nil
                    )
                )
            }
        }
        .mmsDialog(
            isPresented: isExitDialogShown,
            title: "common_confirm_cancel_operation",
            content: "login_resetpassword_cancel_content",
            leftAction: .init(text: "common_cancel", onTrigger: { isExitDialogShown = false }),
            rightAction: .init(
                text: "common_confirm",
                onTrigger: {
                    isExitDialogShown = false
                    navigator.popToRoot()
                }
            )
        )
    }
}

private struct Content: View {
    @Binding var password: String?
    @Binding var confirmPassword: String?
    let passwordVerification: ResetPassword.PasswordVerification?
    let onResetPassword: (String) -> Void
    let onConfirmPopBack: () -> Void

    var body: some View {
        LandingViewScaffold(navItem: .close { onConfirmPopBack() }, items: [.cs()]) {
            VStack(spacing: 0) {
                Text("login_resetpassword_step3_title")
                    .font(.system(size: 14, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("login_resetpassword_step3_title_2")
                    .font(.system(size: 24, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer(minLength: 30)

                PasswordConfirmView(
                    password: $password ?? "",
                    passwordConfirm: $confirmPassword ?? "",
                    errorMessage: passwordVerification?.errorMessage()
                )

                Spacer(minLength: 12)

                Text("common_password_tips_1")
                    .font(.system(size: 14, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer(minLength: 40)

                Button("common_next") {
                    if let password { onResetPassword(password) }
                }
                .disabled(passwordVerification != .valid)
            }
            .padding(.horizontal, 30)
        }
    }
}

private extension ResetPassword.PasswordVerification {
    func errorMessage() -> LocalizedStringKey? {
        switch self {
        case .errorFormat:
            "common_field_format_incorrect"
        case .notMatch:
            "register_step2_password_not_match"
        case .isEmpty:
            "common_password_not_filled"
        case .valid:
            nil
        }
    }
}

struct Step3ContentView_Previews: PreviewProvider {
    static var previews: some View {
        Content(
            password: .constant(nil),
            confirmPassword: .constant(nil),
            passwordVerification: nil,
            onResetPassword: { _ in },
            onConfirmPopBack: {}
        )
        .environment(\.theme, .default)
    }
}
