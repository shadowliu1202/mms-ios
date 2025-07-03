import shared
import SwiftUI

extension View {
    func registerOtpLogin() -> some View {
        navigationDestination(for: OtpLoginScreen.Destination.self) { _ in
            OtpLoginScreen()
                .registerOtpLoginStep2()
        }
    }
}

struct OtpLoginScreen: View {
    struct Destination: Hashable {}
    @StateObject private var viewModel = OtpLoginObject()
    @State private var alertExceedResendLimit: Bool = false
    @Environment(\.handleError) var handleError
    @Environment(\.showToast) var showToast
    @Environment(\.navigator) var navigator
    var body: some View {
        LandingViewScaffold(items: [.cs()], scrollable: false) {
            OtpLoginView(
                state: viewModel.state,
                selectedMethod: $viewModel.accountType,
                otpStatus: viewModel.otpStatus,
                onInputChange: viewModel.clearErrorMessage,
                requestOTP: viewModel.requestOTP
            )
            .onAppear { viewModel.refreshOtpStatus() }
            .disabled(viewModel.state.isProcessing)
            .onConsume(viewModel, handleError) { event in
                switch event {
                case let .exceedResendLimit(selectMethod):
                    alertExceedResendLimit = true
                case let .moveToNextStep(type, identity):
                    showToast(.init(text: "common_otp_send_success", type: .success))
                    navigator.append(OtpLoginStep2Screen.Destination(type: type, identity: identity))
                }
            }
            .mmsDialog(
                isPresented: alertExceedResendLimit,
                title: "common_tip_title_warm",
                content: viewModel.accountType == .mobile ? "common_sms_otp_exeed_send_limit" : "common_email_otp_exeed_send_limit",
                confirmAction: .init(
                    text: "common_confirm",
                    onTrigger: { alertExceedResendLimit = false }
                )
            )
        }
    }
}

private struct OtpLoginView: View {
    let state: OtpLoginObject.State
    @Binding var selectedMethod: AccountSelection
    let otpStatus: OtpStatus
    let onInputChange: (AccountSelection) -> Void
    let requestOTP: (AccountSelection, String) -> Void

    @State var mobileErrorMessageKey: LocalizedStringKey? = nil
    @State var emailErrorMessageKey: LocalizedStringKey? = nil

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                Text("login_by_otp_step_1_title")
                    .font(.system(size: 14, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("login_by_otp_step_1_description")
                    .font(.system(size: 24, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer().fixed(30)
                Picker("", selection: $selectedMethod) {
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
            TabView(selection: $selectedMethod) {
                ForEach(AccountSelection.allCases) { type in
                    switch type {
                    case .mobile:
                        phoneForm().tag("mobile")
                    case .email:
                        emailForm().tag("email")
                    }
                }
            }
            .tag("tabView")
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(.container, edges: .bottom)
        }
    }
}

private extension OtpLoginView {
    @ViewBuilder
    private func phoneForm() -> some View {
        if otpStatus.isSmsActive {
            AccountInputFormPage(
                locale: state.locale,
                accountType: .mobile,
                errorMsg: $mobileErrorMessageKey,
                lockSeconds: .zero,
                submit: requestOTP
            )
        } else {
            maintenanceView("login_servce_unaviable")
        }
    }

    @ViewBuilder
    private func emailForm() -> some View {
        if otpStatus.isMailActive {
            AccountInputFormPage(
                locale: state.locale,
                accountType: .email,
                errorMsg: $emailErrorMessageKey,
                lockSeconds: .zero,
                submit: requestOTP
            )
        } else {
            maintenanceView("login_servce_unaviable")
        }
    }

    @ViewBuilder
    private func maintenanceView(_ key: LocalizedStringKey) -> some View {
        VStack(spacing: 0) {
            Spacer().fixed(40)
            Image("Maintenance")
            Text(key)
                .font(.system(size: 14, weight: .regular))
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.horizontal, 30)
    }
}

#Preview {
    OtpLoginView(
        state: .init(),
        selectedMethod: .constant(.mobile),
        otpStatus: .init(isSmsActive: true, isMailActive: true),
        onInputChange: { _ in },
        requestOTP: { _, _ in }
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}

#Preview {
    OtpLoginView(
        state: .init(),
        selectedMethod: .constant(.mobile),
        otpStatus: .init(isSmsActive: false, isMailActive: false),
        onInputChange: { _ in },
        requestOTP: { _, _ in }
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
