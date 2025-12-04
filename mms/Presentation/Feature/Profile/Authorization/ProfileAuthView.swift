import SwiftUI

struct ProfileAuthView: View {
    @Environment(\.handleError) var handleError
    @Environment(\.navigator) var navigator
    @Environment(MmsViewModel.self) var mmsViewModel
    @State private var model = ProfileAuthModel()
    @State private var showIncorrectHint: Bool = false
    @State private var showLogoutAlert: Bool = false

    let onClose: () -> Void
    let onVerified: () -> Void

    var body: some View {
        ProfileAuthContent(
            showIncorrectHint: $showIncorrectHint,
            onClose: { onClose() },
            onVerify: { password in model.verify(password: password) },
            navigateToForgetPassword: {
                navigator.append(LobbyForgetPasswordRequestView.Destination())
                onClose()
            }
        )
        .alert("common_tip_title_warm", isPresented: $showLogoutAlert) {
            Button("common_confirm") {
                mmsViewModel.logout()
                onClose()
            }
        } message: {
            Text("kyc_over_password_limit")
        }
        .onConsume(model, handleError) { event in
            switch event {
            case .verified:
                onVerified()
            case .wrongPassword:
                showIncorrectHint = true
            case .kickOut:
                showLogoutAlert = true
            }
        }
    }
}

private struct ProfileAuthContent: View {
    @State private var isPasswordVisible: Bool = false
    @State private var password: String? = nil

    @Binding var showIncorrectHint: Bool

    let onClose: () -> Void
    let onVerify: (String) -> Void
    let navigateToForgetPassword: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack {
                Image(.key)
                Spacer().height(16)
                Text("kyc_form_security_verification")
                    .themeFont(.title2)
                    .bold()
                Spacer().height(8)

                Text("accinfo_enter_password")
                    .multilineTextAlignment(.center)
                    .themeFont(.body)
                Spacer().height(24)

                Group {
                    if isPasswordVisible {
                        TextField(
                            "",
                            text: $password ?? "",
                            prompt: Text("common_password")
                                .fontWeight(.regular)
                                .foregroundStyle(.themeColor(for: .textTertiary))
                        )
                    } else {
                        SecureField(
                            "",
                            text: $password ?? "",
                            prompt: Text("common_password")
                                .fontWeight(.regular)
                                .foregroundStyle(.themeColor(for: .textTertiary))
                        )
                    }
                }
                .submitLabel(.done)
                .onSubmit { if passwordVerification { onVerify(password!) } }
                .textContentType(.password)
                .textFieldStyle(
                    OtpTextFieldStyle(
                        trailingView:
                        AnyView(
                            HStack(spacing: 12) {
                                Button {
                                    withAnimation {
                                        isPasswordVisible.toggle()
                                    }
                                } label: {
                                    Image(isPasswordVisible ? .eyeOpen : .eyeClose)
                                        .renderingMode(.template)
                                        .foregroundStyle(.themeColor(for: .textPrimary))
                                }
                                Button(
                                    action: { onVerify(password!) },
                                    label: {
                                        Text("common_verify")
                                            .themeFont(.callout)
                                            .fontWeight(.medium)
                                            .padding(8)
                                    }
                                )
                                .buttonStyle(.gradient(cornerRadius: 8))
                                .disabled(!passwordVerification)
                            }
                        )
                    )
                )
                .themeFont(.headline)
                .bold()
                .mmsPopover(isPresented: $showIncorrectHint) {
                    Group { Text("kyc_password_incorrect") }
                        .presentationBackground(.themeColor(for: .statusWarning))
                        .foregroundStyle(.themeColor(for: .onStatusWarning))
                }

                Spacer().height(24)

                Button {
                    navigateToForgetPassword()
                } label: {
                    Text("accinfo_forget_password")
                        .themeFont(.body)
                        .bold()
                        .foregroundStyle(.themeColor(for: .primary))
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(32)

            HStack(spacing: 0) {
                Spacer()
                NavigationButton(imageResource: .close) { onClose() }
            }
            .padding(12)
        }
    }

    private var passwordVerification: Bool { password?.isEmpty == false }
}

#Preview {
    ProfileAuthContent(
        showIncorrectHint: .constant(false),
        onClose: {},
        onVerify: { _ in },
        navigateToForgetPassword: {}
    )
    .environment(\.theme, .default)
}
