import Foundation
import shared
import SwiftUI

extension View {
    func lobbyForgetPasswordDestination() -> some View {
        navigationDestination(for: LobbyForgetPasswordRequestView.Destination.self) { _ in
            LobbyForgetPasswordRequestView()
                .resetNewPasswordDestination()
        }
    }
}


struct LobbyForgetPasswordRequestView: View {
    struct Destination: Hashable {}
    @Environment(MmsViewModel.self) var vm
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @Environment(\.dismiss) var dismiss
    @Environment(\.navigator) var navigator
    @Environment(\.configuration) var config

    @State private var model = ResetPasswordRequestModel()
    @State private var showEmailLimitReached: Bool = false
    @State private var showMobileLimitReached: Bool = false
    @State private var showServiceUnavailable: Bool = false
    @State private var verifyingIdentity: String? = nil

    var body: some View {
        let contact =  (vm.playerIdentity as? PlayerIdentity.Member)?.profile.contact
        LobbyForgetPasswordRequestContent(
            contact: contact ,
            onBack: { dismiss() },
            onSubmit: model.request,
        )
        .onConsume(model, handleError) { event in
            switch event {
            case .emailSendLimitExceeded:
                showEmailLimitReached = true
            case .mobileSendLimitExceeded:
                showMobileLimitReached = true
            case let .success(accountType):
                showToast(
                    .init(
                        image: .key,
                        content: "common_otp_send_success",
                        type: .general,
                        position: .center
                    )
                )
                verifyingIdentity = switch accountType {
                case .email: contact!.email
                case .mobile: contact!.mobile
                }
            case .underMaintenance:
                showServiceUnavailable = true
            }
        }
        .adaptiveSheet(isPresented: Binding(get: { verifyingIdentity != nil }, set: { _ in verifyingIdentity = nil })) {
            LobbyForgetPasswordVerificationView(
                identity: verifyingIdentity!,
                onClose: { verifyingIdentity = nil },
                onFailed: {
                    navigator.append(
                        ResultView.Destination(
                            image: .failure,
                            title: "common_security_error",
                            message: "common_warning_rapid_operation",
                            action: { navigator.popToRoot() }
                        )
                    )
                    verifyingIdentity = nil
                },
                onVerified: {
                    navigator.append(ResetNewPasswordView.Destination())
                    verifyingIdentity = nil
                }
            )
            .interactiveDismissDisabled()
        }
        .alert("common_kindly_remind", isPresented: $showEmailLimitReached) {
            Button("common_ok") {}
        } message: {
            Text("common_email_send_limit \(config.timeZone.offsetFromMidnight())")
        }
        .alert("common_kindly_remind", isPresented: $showMobileLimitReached) {
            Button("common_ok") {}
        } message: {
            Text("common_mobile_send_limit \(config.timeZone.offsetFromMidnight())")
        }
        .alert("common_kindly_remind", isPresented: $showServiceUnavailable) {
            Button("common_ok") {}
        } message: {
            Text("common_service_unavailable_try_again")
        }
    }
}


private struct LobbyForgetPasswordRequestContent: View {
    @State private var accountType: AccountType = .mobile
    
    let contact: MemberProfile.Contact?
    let onBack: () -> Void
    let onSubmit: (AccountType) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(.help)

                Spacer().frame(height: 12)

                Text("accinfo_forget_password_title")
                    .themeFont(.title)
                    .bold()
                Spacer().frame(height: 32)

                LoadingContainer(contact) { contact in
                    Picker(selection: $accountType) {
                        ForEach(AccountType.allCases, id: \.self) {
                            Text(displayText($0))
                                .selectionDisabled($0 == .email && contact.email == nil)
                        }
                    } label: {}
                        .pickerStyle(.segmented)

                    Spacer().frame(height: 16)

                    Button { onSubmit(accountType) }
                        label: {
                            Text("common_continue")
                                .themeFont(.title3)
                                .bold()
                                .padding(12)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.gradient())
                }
            }
            .padding(.horizontal, 32)
        }
        .topBar(
            leadingView: { NavigationButton(imageResource: .chevronLeft) { onBack() } },
            trailingView: { MenuBalanceView() }
        )
    }

    private func displayText(_ accountType: AccountType) -> LocalizedStringKey {
        switch accountType {
        case .email:
            "common_email"
        case .mobile:
            "accinfo_phone"
        }
    }
}

#Preview {
    LobbyForgetPasswordRequestContent(
        contact: .init(email: nil, mobile: "12456789"),
        onBack: {},
        onSubmit: { _ in }
    )
    .environment(\.theme, .default)
}

#Preview {
    LobbyForgetPasswordRequestContent(
        contact: .init(email: "aaa@a.a", mobile: "12456789"),
        onBack: {},
        onSubmit: { _ in }
    )
    .environment(\.theme, .default)
}
