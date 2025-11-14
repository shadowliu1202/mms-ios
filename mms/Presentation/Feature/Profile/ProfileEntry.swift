import SwiftUI

extension View {
    func profileEntry() -> some View {
        modifier(ProfileEntryModifier())
    }
}

private struct ProfileEntryModifier: ViewModifier {
    @AppStorage("ProfileLastValidateDate", store: UserDefaults.scoped) private var lastValidateDate: Date = .distantPast
    @State private var isProfileVerificationShow = false
    @State private var subpage: ProfileSubpage? = nil
    @Environment(\.navigator) private var navigator

    func body(content: Content) -> some View {
        content
            .onEnterProfile { subpage in
                self.subpage = subpage
                if lastValidateDate < Date().addingTimeInterval(-10 * 60) {
                    isProfileVerificationShow = true
                } else {
                    navigator.append(ProfileView.Destination())
                    navigateSubpage()
                }
            }
            .adaptiveSheet(isPresented: $isProfileVerificationShow) {
                ProfileValidationView(
                    onClose: { isProfileVerificationShow = false },
                    onVerified: {
                        isProfileVerificationShow = false
                        lastValidateDate = Date()
                        navigator.append(ProfileView.Destination())
                        navigateSubpage()
                    }
                )
                .interactiveDismissDisabled()
                .presentationDragIndicator(.hidden)
                .presentationCornerRadius(24)
            }
    }

    private func navigateSubpage() {
        switch subpage {
        case .kyc:
            navigator.append(IdentityVerificationView.Destination())
        case .none:
            break
        }
    }
}
