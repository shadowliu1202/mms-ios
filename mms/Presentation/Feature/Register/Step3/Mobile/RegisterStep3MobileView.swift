import Combine
import Foundation
import shared
import SwiftUI

private enum DialogType {
    case exceedResendLimit, confirmExitFlow
}

extension View {
    func registerStep3MobileDestination() -> some View {
        navigationDestination(for: RegisterStep3MobileRoute.Destination.self) {
            RegisterStep3MobileRoute(identity: $0.identity)
        }
    }
}

struct RegisterStep3MobileRoute: View {
    struct Destination: Hashable {
        let identity: String
    }

    @State private var viewModel = RegisterStep3Mobile()
    let identity: String

    var body: some View {
        RegisterStep3MobileView(viewModel: viewModel, identity: identity)
    }
}

struct RegisterStep3MobileView: View {
    @AppStorage(UserDefaults.playerLocale) private var localeString: String = SupportLocaleCompanion().list().first!.cultureCode
    @Environment(MmsViewModel.self) var vm: MmsViewModel
    @Environment(\.showToast) var showToast
    @Environment(\.navigator) var navigator

    @Bindable var viewModel: RegisterStep3Mobile
    @State private var dialogType: DialogType? = nil

    let errorDestination = ErrorPage.Destination(
        title: "register_step4_title_fail",
        message: "register_step4_content_fail",
        button: "register_step4_retry_signup",
        backAction: nil
    )

    let identity: String

    var body: some View {
        Content(
            identity: identity,
            otpCode: $viewModel.otpCode,
            dialogType: $dialogType,
            isOtpValid: viewModel.isOtpValid,
            isProcessing: viewModel.isProcessing,
            errorKey: viewModel.warningMessage,
            onClickVerified: { otp in viewModel.verifyOtp(otpCode: otp) },
            onClickResend: { viewModel.resendOtp() },
            moveToError: { navigator.append(errorDestination) },
            popToRoot: { navigator.popToRoot() }
        )
        .onConsume(viewModel) { event in
            switch event {
            case .verified:
                Task {
                    vm.login(playerLocale: SupportLocaleCompanion().create(language: localeString))
                }
            case .exceedResendLimit:
                dialogType = .exceedResendLimit
            case .fatalError:
                navigator.append(errorDestination)
            case .resendSuccess:
                showToast(.init(text: "common_otp_send_success", type: .success))
            }
        }
    }
}

private struct Content: View {
    let identity: String
    @Binding var otpCode: String
    @Binding var dialogType: DialogType?
    let isOtpValid: Bool
    let isProcessing: Bool
    let errorKey: LocalizedStringKey?
    let onClickVerified: (String) -> Void
    let onClickResend: () -> Void
    let moveToError: () -> Void
    let popToRoot: () -> Void

    var body: some View {
        LandingViewScaffold(
            navItem: .close { dialogType = .confirmExitFlow },
            items: [.cs()]
        ) {
            VStack(spacing: 0) {
                Group {
                    Text("register_step3_title_1")
                    Text("register_step3_verify_by_phone_title")
                        .font(.system(size: 24, weight: .semibold))

                    Spacer(minLength: 12)

                    Text("common_otp_sent_content_mobile")
                    Text(identity)
                }
                .font(.system(size: 14, weight: .medium))
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 30)

                if let key = errorKey {
                    errorMessage(key)
                }

                TextField("OTP", text: $otpCode)

                Spacer(minLength: 40)

                Button {
                    onClickVerified(otpCode)
                } label: {
                    Text("common_verify")
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
                .buttonStyle(.fill)
                .disabled(!isOtpValid || isProcessing)

                Spacer(minLength: 24)

                ResendHint(onResend: onClickResend)
            }
            .padding(.horizontal, 32)
        }
        .step3Dialog(dialogType: $dialogType, onPopToRoot: popToRoot, moveToErrorPage: moveToError)
    }

    @ViewBuilder
    private func errorMessage(_ key: LocalizedStringKey) -> some View {
        Group {
            Text(key)
            Spacer().frame(height: 12)
        }
    }
}

private struct ResendHint: View {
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
        onPopToRoot: @escaping () -> Void,
        moveToErrorPage: @escaping () -> Void
    ) -> some View {
        switch dialogType.wrappedValue {
        case .none:
            self

        case .confirmExitFlow:
            mmsDialog(
                isPresented: true,
                title: "common_tip_title_unfinished",
                content: "common_tip_content_unfinished",
                leftAction: .init(text: "common_cancel", onTrigger: { dialogType.wrappedValue = nil }),
                rightAction: .init(
                    text: "common_confirm",
                    onTrigger: {
                        onPopToRoot()
                        dialogType.wrappedValue = nil
                    }
                )
            )

        case .exceedResendLimit:
            mmsDialog(
                isPresented: true,
                title: "common_tip_title_warm",
                content: "common_sms_otp_exeed_send_limit",
                confirmAction: .init(
                    text: "common_close",
                    onTrigger: {
                        moveToErrorPage()
                        dialogType.wrappedValue = nil
                    }
                )
            )
        }
    }
}

#Preview {
    Content(
        identity: "0123456789",
        otpCode: .constant(""),
        dialogType: .constant(nil),
        isOtpValid: true,
        isProcessing: false,
        errorKey: nil,
        onClickVerified: { _ in },
        onClickResend: {},
        moveToError: {},
        popToRoot: {}
    )
    .environment(MmsViewModel())
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
