import shared
import SwiftUI

struct KycStatusView: View {
    let status: KycStatus
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 4) {
                Image(.Module.deposit)
                    .renderingMode(.template)
                Text("kyc_form_identity_verification")
                    .themeFont(.title3)
                    .bold()
                if [KycStatus.pending, KycStatus.pendingResubmit].contains(status) {
                    Image(.chevronRight)
                        .renderingMode(.template)
                }
                Spacer()
            }
            VStack(alignment: .leading, spacing: 10) {
                Text(statusKey())
                    .bold()
                Text(descriptionKey())
            }
            .themeFont(.body)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .inset(by: 0.5)
                    .stroke(.white.opacity(0.5), lineWidth: 1)
            )
        }
        .foregroundStyle(.white)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(backgroundColor())
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.25), radius: 1.5, x: 0, y: 1)
    }

    private func backgroundColor() -> some ShapeStyle {
        switch status {
        case .pending, .pendingResubmit:
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 1, green: 0.67, blue: 0), location: 0.00),
                    Gradient.Stop(color: Color(red: 1, green: 0.5, blue: 0), location: 1.00),
                ],
                startPoint: UnitPoint(x: 0.45, y: 0),
                endPoint: UnitPoint(x: 0.45, y: 1)
            )
        case .processingId, .processingCall:
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 0.3, green: 0.65, blue: 1), location: 0.00),
                    Gradient.Stop(color: Color(red: 0.27, green: 0.48, blue: 0.9), location: 1.00),
                ],
                startPoint: UnitPoint(x: 0.54, y: 0),
                endPoint: UnitPoint(x: 0.54, y: 0.98)
            )
        case .verified:
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 0.48, green: 0.8, blue: 0.32), location: 0.00),
                    Gradient.Stop(color: Color(red: 0.22, green: 0.7, blue: 0.21), location: 1.00),
                ],
                startPoint: UnitPoint(x: 0.1, y: 0),
                endPoint: UnitPoint(x: 0.1, y: 1)
            )
        }
    }

    private func statusKey() -> LocalizedStringKey {
        switch status {
        case .pending:
            "kyc_form_not_verified"
        case .pendingResubmit:
            "kyc_form_action_required"
        case .processingId, .processingCall:
            "common_processing"
        case .verified:
            "kyc_form_verified"
        }
    }

    private func descriptionKey() -> LocalizedStringKey {
        switch status {
        case .pending:
            "kyc_form_not_verified_content"
        case .pendingResubmit:
            "kyc_action_required_content"
        case .processingId:
            "kyc_form_processing_content_1"
        case .processingCall:
            "kyc_form_processing_content_2"
        case .verified:
            "kyc_form_verified_content"
        }
    }
}

#Preview {
    ScrollView {
        VStack {
            ForEach(KycStatus.allCases, id: \.self) { status in
                KycStatusView(status: status)
            }
        }
    }
    .environment(\.theme, .default)
}
