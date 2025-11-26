import SwiftUI

struct OtpTextField: View {
    @Binding var otp: String?
    @Binding var showIncorrectOtpHint: Bool

    let onVerify: (String) -> Void

    var body: some View {
        TextField(
            "",
            text: $otp ?? "",
            prompt: Text("Verification Code")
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
                        Text("Verify")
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
            Group { Text("The verification code is incorrect!") }
                .presentationBackground(.themeColor(for: .statusWarning))
                .foregroundStyle(.themeColor(for: .onStatusWarning))
        }
    }

    private var otpVerification: Bool { otp?.count == 6 && otp?.allSatisfy(\.isNumber) == true }
}
