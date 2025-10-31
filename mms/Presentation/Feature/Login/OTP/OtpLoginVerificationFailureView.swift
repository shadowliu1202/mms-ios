import SwiftUI

struct OtpLoginVerificationFailureView: View {
    let onDismiss: () -> Void
    
    var body: some View {
        VStack {
            Spacer().height(32)
            Image(.sheetFailure)
            Spacer().height(16)
            Text("Security Verification Failed")
                .multilineTextAlignment(.center)
                .themeFont(.title2)
                .bold()
            Spacer().height(8)
            Text("Your attempt frequency is too much and you have not entered the correct information.")
                .multilineTextAlignment(.center)
                .themeFont(.body)
            Spacer().height(24)
            Button { onDismiss() } label: {
                Text("Confirm")
                    .bold()
                    .frame(maxWidth: .infinity)
                    .padding(12)
            }
            .buttonStyle(.gradient())
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, alignment: .center)
    }
}


#Preview{
    Text("Preview")
        .adaptiveSheet(isPresented: .constant(true)) {
            OtpLoginVerificationFailureView(onDismiss: {})
            .presentationCornerRadius(24)
        }
        .environment(\.theme, .default)
}
