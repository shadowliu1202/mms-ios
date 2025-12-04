import SwiftUI

struct OtpTextField: View {
    @Binding var otp: String?
    @Binding var showIncorrectOtpHint: Bool

    let onVerify: (String) -> Void

    var body: some View {
        TextField(
            "",
            text: $otp ?? "",
            prompt: Text("login_verification_code")
                .fontWeight(.regular)
                .foregroundStyle(.themeColor(for: .textTertiary))
        )
        .numericOnly(text: $otp)
        .textContentType(.oneTimeCode)
        .keyboardType(.numberPad)
        .textFieldStyle(
            OtpTextFieldStyle(
                trailingView: Button(
                    action: { onVerify(otp!) },
                    label: {
                        Text("common_verify")
                            .themeFont(.callout)
                            .fontWeight(.medium)
                            .padding(8)
                    }
                )
                .buttonStyle(.gradient(cornerRadius: 8))
                .disabled(!otpVerification)
            )
        )
        .submitLabel(.done)
        .onSubmit {
            if otpVerification {
                onVerify(otp!)
            }
        }
        .themeFont(.headline)
        .bold()
        .mmsPopover(isPresented: $showIncorrectOtpHint) {
            Group { Text("signup_signup_033") }
                .presentationBackground(.themeColor(for: .statusWarning))
                .foregroundStyle(.themeColor(for: .onStatusWarning))
        }
    }

    private var otpVerification: Bool { otp?.count == 6 && otp?.allSatisfy(\.isNumber) == true }
}
