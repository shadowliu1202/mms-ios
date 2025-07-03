import Foundation
import shared
import SwiftUI

private enum DialogType {
    case verificationFailed, exceedSendLimit, confirmExitFlow
}

extension View {
    func registerStep3EmailDestination() -> some View {
        navigationDestination(for: RegisterStep3EmailRoute.Destination.self) {
            RegisterStep3EmailRoute(identity: $0.identity, password: $0.password)
        }
    }
}

struct RegisterStep3EmailRoute: View {
    struct Destination: Hashable {
        let identity: String
        let password: String
    }

    @StateObject private var viewModel = RegisterStep3Email()

    let identity: String
    let password: String

    var body: some View {
        RegisterStep3EmailView(identity: identity, password: password, viewModel: viewModel)
    }
}

struct RegisterStep3EmailView: View {
    let identity: String
    let password: String

    @ObservedObject var viewModel: RegisterStep3Email
    @EnvironmentObject private var mmsViewModel: MmsViewModel
    @Environment(\.navigator) var navigator
    @Environment(\.showToast) var showToast
    @State private var dialogType: DialogType?

    var body: some View {
        Content(
            isAutoVerify: $viewModel.isAutoVerify,
            dialogType: $dialogType,
            isAutoVerifyShow: viewModel.isAutoVerifyShown,
            identity: identity,
            onResend: { viewModel.resend() },
            onVerify: { viewModel.manualVerify(identity, password) },
            onPopToRoot: { navigator.popToRoot() }
        )
        .task { await viewModel.initialize(identity: identity, password: password) }
        .onConsume(viewModel) { event in
            switch event {
            case .verified(let playerLocale):
                mmsViewModel.login(playerLocale: playerLocale)
            case .invalid:
                dialogType = .verificationFailed
            case .resendSuccess:
                showToast(.init(text: "common_otp_send_success", type: .success))
            case .exceedLimit:
                dialogType = .exceedSendLimit
            }
        }
    }
}

private struct Content: View {
    @Binding var isAutoVerify: Bool
    @Binding var dialogType: DialogType?

    let isAutoVerifyShow: Bool
    let identity: String
    let onResend: () -> Void
    let onVerify: () -> Void
    let onPopToRoot: () -> Void

    var body: some View {
        LandingViewScaffold(
            navItem: .close { dialogType = .confirmExitFlow },
            items: [.cs()]
        ) {
            VStack(spacing: 0) {
                if isAutoVerifyShow {
                    Toggle("(QAT) Auto verify", isOn: $isAutoVerify)
                }

                Text("register_step3_title_1")
                    .font(.system(size: 14, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("register_step3_verify_by_email_title")
                    .font(.system(size: 24, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Spacer().frame(height: 12)
                Text("register_step3_content_email \(identity)")
                    .font(.system(size: 14, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Spacer().frame(height: 40)

                Button {
                    if let mailUrl = URL(string: "message://"), UIApplication.shared.canOpenURL(mailUrl) {
                        UIApplication.shared.open(mailUrl, options: [:], completionHandler: nil)
                    }
                } label: {
                    Text("register_step3_open_mail")
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }

                Spacer().frame(height: 24)
                ResendHint(accountType: .email, onResend: { onResend() })

                Spacer().frame(height: 24)

                (
                    Text("register_step3_mail_varify_hint")
                        + Text(" ")
                        + Text("register_step3_mail_varify_hint_highlight_link")
                )
                .tint(.primaryDefault)
                .environment(\.openURL, .init(handler: { _ in
                    onVerify()
                    return .handled
                }))
                .font(.system(size: 14, weight: .regular))
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 30)
        }
        .step3Dialog(dialogType: $dialogType, onPopToRoot: onPopToRoot)
    }
}

private struct ResendHint: View {
    let accountType: AccountSelection
    let onResend: () -> Void
    @State var countDown: Duration = .seconds(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        (
            Text("common_otp_resend_tips \(countDown.toMinuteSecondString())")
                + Text(" ")
                + Text("common_resendotp_link")
        )
        .tint(countDown == .zero ? .primaryDefault : Color(uiColor: .primaryDefault.withAlphaComponent(0.5)))
        .font(.system(size: 14, weight: .regular))
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .environment(\.openURL, OpenURLAction { _ in
            if countDown == .zero {
                countDown = .seconds(BrandConfiguration.OTP_RESENT_INTERVAL_SECONDS)
                startTimer()
                onResend()
            }
            return .handled
        })
        .onReceive(timer) { _ in
            if countDown > .zero {
                countDown -= .seconds(1)
            } else {
                countDown = .zero
                stopTimer()
            }
        }

        if accountType == .email {
            Text("common_email_spam_check")
                .font(.system(size: 14))
                .frame(maxWidth: .infinity)
        }
    }

    func stopTimer() {
        timer.upstream.connect().cancel()
    }

    func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    }
}

private extension View {
    @ViewBuilder
    func step3Dialog(
        dialogType: Binding<DialogType?>,
        onPopToRoot: @escaping () -> Void
    ) -> some View {
        switch dialogType.wrappedValue {
        case .none:
            self

        case .confirmExitFlow:
            mmsDialog(
                isPresented: true,
                title: "common_confirm_cancel_operation",
                content: "login_resetpassword_cancel_content",
                leftAction: .init(text: "common_cancel", onTrigger: { dialogType.wrappedValue = nil }),
                rightAction: .init(
                    text: "common_confirm",
                    onTrigger: {
                        onPopToRoot()
                        dialogType.wrappedValue = nil
                    }
                )
            )

        case .exceedSendLimit:
            mmsDialog(
                isPresented: true,
                title: "common_tip_title_warm",
                content: "common_email_otp_exeed_send_limit",
                confirmAction: .init(
                    text: "common_close",
                    onTrigger: {
                        onPopToRoot()
                        dialogType.wrappedValue = nil
                    }
                )
            )

        case .verificationFailed:
            mmsDialog(
                isPresented: true,
                title: "common_tip_title_warm",
                content: "register_step3_verification_pending",
                confirmAction: .init(
                    text: "common_close",
                    onTrigger: { dialogType.wrappedValue = nil }
                )
            )
        }
    }
}

struct RegisterStep3EmailView_Preview: PreviewProvider {
    static var previews: some View {
        Content(
            isAutoVerify: .constant(true),
            dialogType: .constant(nil),
            isAutoVerifyShow: true,
            identity: "abc@def.ghi",
            onResend: {},
            onVerify: {},
            onPopToRoot: {}
        )
    }
}
