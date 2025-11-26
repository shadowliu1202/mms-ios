import SwiftUI

struct OtpLoginVerificationFailureView: View {
    let onDismiss: () -> Void
    
    var body: some View {
        VStack {
            Spacer().height(32)
            Image(.sheetFailure)
            Spacer().height(16)
            Text("common_security_error")
                .multilineTextAlignment(.center)
                .themeFont(.title2)
                .bold()
            Spacer().height(8)
            Text("common_warning_rapid_operation")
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
