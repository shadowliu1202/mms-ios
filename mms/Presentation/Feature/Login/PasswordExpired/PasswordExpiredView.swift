import shared
import SwiftUI
import Theming

extension View {
    func passwordExpired() -> some View {
        modifier(PasswordExpiredModifier())
    }
}

private struct PasswordExpiredModifier: ViewModifier {
    @Environment(MmsViewModel.self) var vm
    @State private var isPresented: Bool = false
    @State private var path = NavigationPath()

    func body(content: Content) -> some View {
        content
            .onAppear { setIsPresented(by:vm.playerIdentity) }
            .onChange(of: vm.playerIdentity) { setIsPresented(by: vm.playerIdentity) }
            .fullScreenCover(isPresented: $isPresented) {
                NavigationStack(path: $path) {
                    PasswordExpiredView(
                        onNavSuccess: {
                            path.append(
                                ResultView.Destination(
                                    image: .Status.succeeded,
                                    title: "accinfo_success_title",
                                    message: "accinfo_success_content",
                                    action: {
                                        path.removeLast(path.count)
                                        vm.logout()
                                    }
                                )
                            )
                        }
                    )
                    .resultDestination()
                }
            }
    }

    private func setIsPresented(by identity: PlayerIdentity) {
        switch onEnum(of: identity) {
        case .guest:
            isPresented = false
        case let .member(member):
            isPresented = member.profile.isPasswordExpired
        }
    }
}

struct PasswordExpiredView: View {
    struct Destination: Hashable {}
    @Environment(\.dismiss) var dismiss
    @Environment(\.handleError) var handleError

    @State private var model = PasswordExpiredModel()
    @Environment(MmsViewModel.self) var vm

    let onNavSuccess: () -> Void

    var body: some View {
        PasswordExpiredContent(
            onTerminate: {
                vm.logout()
                dismiss()
            },
            onSubmit: {
                model.changePassword(password: $0)
            }
        )
        .onConsume(model, handleError) { event in
            switch event {
            case .success:
                onNavSuccess()
            }
        }
    }
}

private struct PasswordExpiredContent: View {
    private enum Fields: Hashable {
        case password, confirmPassword
    }

    @FocusState private var focusState: Fields?
    @State private var isPasswordVisible = false
    @State private var isConfirmPasswordVisible = false
    @State private var isConfirmLeavingShown: Bool = false

    @State var password: String?
    @State var verification: [PasswordValidator.Verification] = []
    @State var confirmPassword: String?
    @State var confirmVerification: PasswordValidator.ConfirmVerification?

    let onTerminate: () -> Void
    let onSubmit: (String) -> Void

    var body: some View {
        Scaffold {
            VStack(spacing: 0) {
                Image(.Module.forgetPassword)
                Spacer().height(12)

                Text("accinfo_setup_password")
                    .themeFont(.title2)
                    .bold()

                Spacer().height(8)

                Text("accinfo_password_expired_description")
                    .themeFont(.body)
                    .multilineTextAlignment(.center)

                Spacer().height(32)

                PasswordTextField(
                    password: $password,
                    verification: verification
                )
                .focused($focusState, equals: .password)
                .submitLabel(.next)
                .onSubmit { focusState = .confirmPassword }
                .onChange(of: password) {
                    verification = PasswordValidator.verify(password)
                    confirmVerification = PasswordValidator.validateMatch(password, confirmPassword)
                }

                Spacer().height(16)

                ConfirmPasswordTextField(
                    confirmPassword: $confirmPassword,
                    verification: confirmVerification
                )
                .focused($focusState, equals: .confirmPassword)
                .submitLabel(.next)
                .onSubmit { if isSubmitEnabled() { onSubmit(password!) } }
                .onChange(of: confirmPassword) { confirmVerification = PasswordValidator.validateMatch(password, confirmPassword) }

                Spacer().height(16)

                Button { onSubmit(password!) }
                    label: {
                        Text("common_setup")
                            .themeFont(.title3)
                            .bold()
                            .padding(12)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.gradient())
                    .disabled(!isSubmitEnabled())
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(.horizontal, 32)
        }
        .mmsTopBar(leadingView: { NavigationButton.close { isConfirmLeavingShown = true } })
        .confirmationDialog(
            "common_confirm_leaving_title",
            isPresented: $isConfirmLeavingShown,
            titleVisibility: .visible
        ) {
            Button("common_leave", role: .destructive) { onTerminate() }
        } message: {
            Text("accinfo_password_expired_leave_description")
        }
    }

    private func isSubmitEnabled() -> Bool {
        verification.contains(.valid) && confirmVerification == .valid
    }
}

#Preview {
    PasswordExpiredContent(
        onTerminate: {},
        onSubmit: { _ in }
    )
    .environment(\.theme, .default)
}
