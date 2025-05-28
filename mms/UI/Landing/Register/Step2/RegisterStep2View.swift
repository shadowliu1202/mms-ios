import Combine
import shared
import SwiftUI

extension View {
    func registerStep2Destination() -> some View {
        navigationDestination(for: RegisterStep2Route.Destination.self, destination: { _ in RegisterStep2Route() })
    }
}

struct RegisterStep2Route: View {
    struct Destination: Hashable {}

    @StateObject private var viewModel = RegisterStep2()
    var body: some View {
        RegisterStep2View(viewModel: viewModel)
    }
}

struct RegisterStep2View: View {
    @ObservedObject var viewModel: RegisterStep2
    @Environment(\.dismiss) var dismiss
    @Environment(\.showToast) var showToast
    @Environment(\.navigator) var navigator

    @State private var mobileError: RegisterStep2.Warning? = nil
    @State private var emailError: RegisterStep2.Warning? = nil
    @State private var showServiceBlockedDialog: Bool = false

    var body: some View {
        Content(
            accountType: $viewModel.accountType,
            mobileErrorType: $mobileError,
            emailErrorType: $emailError,
            otpStatus: viewModel.otpStatus,
            locale: viewModel.locale,
            requestRegister: viewModel.requestRegister
        )
        .task { await viewModel.initialize() }
        .onConsume({ _ in }, viewModel) { event in
            switch event {
            case .blocked:
                showServiceBlockedDialog = true

            case let .proceedRegistration(type, identity, password):
                showToast(toastItem: .init(
                    text: type == .mobile ? "common_otp_send_success" : "common_otp_mail_send_success",
                    type: .success
                ))
                switch type {
                case .mobile:
                    navigator.append(RegisterStep3MobileRoute.Destination(identity: identity))
                case .email:
                    navigator.append(RegisterStep3EmailRoute.Destination(identity: identity, password: password))
                }

            case let .notifyErrorMessage(accountType, errorType):
                switch accountType {
                case .mobile:
                    mobileError = errorType
                case .email:
                    emailError = errorType
                }
            }
        }
        .disabled(viewModel.isProcessing)
        .mmsDialog(
            isPresented: showServiceBlockedDialog,
            title: "common_tip_title_warm",
            content: "register_step2_unusual_activity",
            confirmAction: MmsDialog.Action(text: "common_determine", onTrigger: { dismiss() })
        )
    }
}

private struct Content: View {
    @Binding var accountType: AccountSelection
    @Binding var mobileErrorType: RegisterStep2.Warning?
    @Binding var emailErrorType: RegisterStep2.Warning?

    let otpStatus: Portal.OtpStatus
    let locale: SupportLocale
    let requestRegister: (AccountSelection, String, String, String) -> Void

    var body: some View {
        LandingViewScaffold(items: [.cs()], scrollable: false, bottomPadding: 0) {
            VStack(spacing: 0) {
                Text("register_step2_title_1")
                    .font(.system(size: 14, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("register_step2_title_2")
                    .font(.system(size: 24, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer().frame(height: 30)
                Picker("", selection: $accountType) {
                    ForEach(AccountSelection.allCases) { type in
                        switch type {
                        case .mobile:
                            Text("common_mobile")
                        case .email:
                            Text("common_email")
                        }
                    }
                }
                .pickerStyle(.segmented)
                Spacer().frame(height: 12)
            }
            .padding(.horizontal, 30)

            TabView(selection: $accountType) {
                ForEach(AccountSelection.allCases) { type in
                    switch type {
                    case .mobile:
                        phoneForm()
                            .tag("mobile")
                    case .email:
                        emailForm()
                            .tag("email")
                    }
                }
            }
            .tag("tabView")
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(.container, edges: .bottom)
        }
    }

    @ViewBuilder
    private func phoneForm() -> some View {
        if otpStatus.isSmsActive {
            RegisterStep2View.AccountInfoView(
                locale: locale,
                accountType: .mobile,
                warningMessage: $mobileErrorType,
                submit: requestRegister
            )
        } else {
            maintenanceView("register_step2_sms_inactive")
        }
    }

    @ViewBuilder
    private func emailForm() -> some View {
        if otpStatus.isMailActive {
            RegisterStep2View.AccountInfoView(
                locale: locale,
                accountType: .email,
                warningMessage: $emailErrorType,
                submit: requestRegister
            )
        } else {
            maintenanceView("register_step2_email_inactive")
        }
    }

    @ViewBuilder
    private func maintenanceView(_ key: LocalizedStringKey) -> some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 40)
            Image(.serviceUnavailable)
            Text(key)
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.horizontal, 30)
    }
}

struct RegisterStep2View_Active_Previews: PreviewProvider {
    @State private static var accountType: AccountSelection = .mobile
    static var previews: some View {
        Content(
            accountType: $accountType,
            mobileErrorType: .constant(nil),
            emailErrorType: .constant(nil),
            otpStatus: .init(isMailActive: true, isSmsActive: true),
            locale: China(),
            requestRegister: { _, _, _, _ in }
        )
    }
}

struct RegisterStep2View_Inactive_Previews: PreviewProvider {
    @State private static var accountType: AccountSelection = .mobile
    static var previews: some View {
        Content(
            accountType: $accountType,
            mobileErrorType: .constant(nil),
            emailErrorType: .constant(nil),
            otpStatus: .init(isMailActive: false, isSmsActive: false),
            locale: China(),
            requestRegister: { _, _, _, _ in }
        )
    }
}
