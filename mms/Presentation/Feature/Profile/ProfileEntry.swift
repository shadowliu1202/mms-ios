import SwiftUI

extension View {
    func profileEntry() -> some View {
        modifier(ProfileEntryModifier())
    }
}

private struct ProfileEntryModifier: ViewModifier {
    private static let ProfileValidateTimeInterval: TimeInterval = 10 * 60

    @AppStorage("ProfileLastValidateDate", store: UserDefaults.scoped) private var lastValidateDate: Date = .distantPast
    @State private var isProfileVerificationShow = false
    @State private var config: EnterProfile.Config = .init()
    @Environment(\.navigator) private var navigator

    func body(content: Content) -> some View {
        content
            .oneClickKycEntry()
            .onEnterProfile { config in
                self.config = config ?? .init()
                if lastValidateDate < Date().addingTimeInterval(-ProfileEntryModifier.ProfileValidateTimeInterval) {
                    isProfileVerificationShow = true
                } else {
                    navigateProfile()
                }
            }
            .adaptiveSheet(isPresented: $isProfileVerificationShow) {
                ProfileValidationView(
                    onClose: { isProfileVerificationShow = false },
                    onVerified: {
                        isProfileVerificationShow = false
                        lastValidateDate = Date()
                        navigateProfile()
                    }
                )
                .interactiveDismissDisabled()
                .presentationDragIndicator(.hidden)
                .presentationCornerRadius(24)
            }
    }

    private func navigateProfile() {
        var transaction = Transaction(animation: .none)
        transaction.disablesAnimations = !config.animation
        withTransaction(transaction) {
            navigator.popToRoot()
            navigator.append(ProfileView.Destination())
        }

        /**
         NavigationPath with rapid succession can lead to unexpected behavior,
         such as task modifier not executing correctly
         **/
        Task { @MainActor in
            await appendSubpage()
        }
    }

    private func appendSubpage() async {
        switch config.enterSubpage {
        case .kyc:
            navigator.append(IdentityVerificationView.Destination())
        case .none:
            break
        }
    }
}
