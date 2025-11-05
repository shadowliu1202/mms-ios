import shared
import SwiftUI
import Theming

extension View {
    func registerDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: RegisterFormView.Destination.self) { _ in
            RegisterFormView()
                .resultDestination(isDrawerOpen: isDrawerOpen)
        }
    }
}

struct RegisterFormView: View {
    struct Destination: Hashable {}

    @Environment(\.navigator) private var navigator
    @Environment(\.dismiss) var dismiss
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError

    @State private var model = RegisterFormModel()
    @State private var showAccountTakenHint: Bool = false
    @State private var showUnusualActivityAlert: Bool = false
    @State private var showServiceUnavailableAlert: Bool = false
    @State private var showLimitReached: Bool = false
    @State private var isVerifyingMobile: Bool = false

    var body: some View {
        RegisterFormContent(
            otpStatus: model.otpStatus,
            firstName: $model.firstName,
            firstNameVerification: model.firstNameVerification,
            lastName: $model.lastName,
            lastNameVerification: model.lastNameVerification,
            password: $model.password,
            passwordVerification: model.passwordVerification,
            confirmPassword: $model.confirmPassword,
            confirmPasswordVerification: model.confirmPasswordVerification,
            mobilePrefix: model.mobilePrefix,
            mobile: $model.mobile,
            mobileVerification: model.mobileVerification,
            showAccountTakenHint: $showAccountTakenHint,
            isFieldsValid: model.isFieldsValid,
            onSubmit: {
                model.submit(
                    firstName: model.firstName!,
                    lastName: model.lastName!,
                    password: model.password!,
                    mobile: model.mobile!
                )
            },
            onPopBack: { dismiss() },
            onNavigateToTermsOfUse: { navigator.append(TermsOfUseScreen.Destination()) },
            onNavigateToPrivacyPolicy: { navigator.append(PrivacyPolicyScreen.Destination()) }
        )
        .task { model.initalize() }
        .adaptiveSheet(isPresented: $isVerifyingMobile) {
            VerifyOtpView(
                mobile: model.mobile ?? "",
                onClose: { isVerifyingMobile = false },
                onVerified: {
                    isVerifyingMobile = false
                    navigator.append(
                        ResultView.Destination(
                            image: .success,
                            title: "Account Successfully Created",
                            message: "You will be redirected to the SP  homepage in 30 seconds."
                        )
                    )
                },
                onFailed: {
                    isVerifyingMobile = false
                    navigator.append(
                        ResultView.Destination(
                            image: .failure,
                            title: "Account Creation Failed...",
                            message: "Please try to sign-up again after ensuring that your contact info is true and valid."
                        )
                    )
                }
            )
            .presentationCornerRadius(24)
            .interactiveDismissDisabled()
        }
        .alert("Service Unavailable", isPresented: $showServiceUnavailableAlert) {
            Button("Confirm") {}
        } message: {
            Text("The service is currently unavailable. Please try again later.")
        }
        .alert("Notice", isPresented: $showUnusualActivityAlert) {
            Button("Confirm") { dismiss() }
        } message: {
            Text("We have detected unusual activity. Please try again later.")
        }
        .alert("Notice", isPresented: $showLimitReached) {
            Button("OK") {}
        } message: {
            Text("This Mobile Number has reached the Sending Limit. Please try again at 08:00 the next day.")
        }
        .onConsume(model, handleError) { event in
            switch event {
            case .accountHasBeenCreated:
                showAccountTakenHint = true
            case .proceedOtpVerification:
                showToast(.init(text: "Verification Code Sent"))
                isVerifyingMobile = true
            case .underMaintenance:
                showServiceUnavailableAlert = true
            case .overDailyLimit:
                showLimitReached = true
            case .frequentRequest:
                showUnusualActivityAlert = true
            }
        }
    }
}

private struct RegisterFormContent: View {
    private enum Fields: Hashable {
        case firstName, lastName, password, confirmPassword, mobile
    }

    private static let termsOfUseURL = "app://terms"
    private static let privacyPolicyURL = "app://privacy"

    @FocusState private var focusState: Fields?
    @State private var isConfirmLeavingShown: Bool = false
    @State private var isTermsOfUseAgreed = false
    @State private var isPasswordVisible = false
    @State private var isConfirmPasswordVisible = false
    @State private var isPrivacyPolicyAgreed = false

    let otpStatus: OtpStatus?
    @Binding var firstName: String?
    let firstNameVerification: RegisterFormModel.NameVerification?
    @Binding var lastName: String?
    let lastNameVerification: RegisterFormModel.NameVerification?
    @Binding var password: String?
    let passwordVerification: RegisterFormModel.PasswordVerification?
    @Binding var confirmPassword: String?
    let confirmPasswordVerification: RegisterFormModel.PasswordConfirmVerification?
    let mobilePrefix: String?
    @Binding var mobile: String?
    let mobileVerification: RegisterFormModel.MobileVerification?
    @Binding var showAccountTakenHint: Bool
    let isFieldsValid: Bool

    var onSubmit: () -> Void = {}
    var onPopBack: () -> Void = {}
    var onNavigateToTermsOfUse: () -> Void = {}
    var onNavigateToPrivacyPolicy: () -> Void = {}

    var body: some View {
        Scaffold {
            VStack(spacing: 0) {
                Image(.signUp)

                Spacer().height(12)

                Text("Sign Up")
                    .themeFont(.title)
                    .bold()

                Spacer().height(32)

                LoadingContainer(otpStatus) { otpStatus in
                    if otpStatus.isSmsActive {
                        formContent()
                    } else {
                        Text("Sorry, this Registration Method is temporarily unavailable.")
                            .themeFont(.body)
                            .multilineTextAlignment(.center)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .padding(.horizontal, 32)
        }
        .topBar(leadingView: { NavigationButton(imageResource: .chevronLeft) { isConfirmLeavingShown = true } })
        .confirmationDialog(
            "Confirm leaving?",
            isPresented: $isConfirmLeavingShown,
            titleVisibility: .visible
        ) {
            Button("Leave", role: .destructive) { onPopBack() }
        } message: {
            Text("You will lose current page.")
        }
    }

    @ViewBuilder
    private func formContent() -> some View {
        let isSubmitEnabled = isFieldsValid && isTermsOfUseAgreed && isPrivacyPolicyAgreed

        VStack(spacing: 32) {
            fields()

            agreements()

            Button {
                focusState = nil
                onSubmit()
            }
            label: {
                Text("Continue")
                    .themeFont(.title3)
                    .bold()
                    .padding(12)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.gradient())
            .disabled(!isSubmitEnabled)
        }
    }

    @ViewBuilder
    private func fields() -> some View {
        VStack(spacing: 8) {
            TextField("", text: $firstName ?? "")
                .textContentType(.givenName)
                .focused($focusState, equals: .firstName)
                .submitLabel(.next)
                .onSubmit { focusState = .lastName }
                .maxInputLength(text: $firstName, 30)
                .textFieldStyle(
                    OutlinedTextFieldStyle(
                        title: "First name",
                        text: firstName,
                        hasError: firstNameVerification != nil && firstNameVerification != .valid
                    )
                )
                .textFieldPopover(
                    shouldDisplayHint: firstNameVerification != .valid,
                    textContent: firstName,
                    backgroundColor: .themeColor(for: .statusFailed),
                    hintContent: { nameVerificationContent(verification: firstNameVerification) }
                )

            TextField("", text: $lastName ?? "")
                .textContentType(.familyName)
                .focused($focusState, equals: .lastName)
                .submitLabel(.next)
                .onSubmit { focusState = .password }
                .maxInputLength(text: $firstName, 30)
                .textFieldStyle(
                    OutlinedTextFieldStyle(
                        title: "Last name",
                        text: lastName,
                        hasError: lastNameVerification != nil && lastNameVerification != .valid
                    )
                )
                .textFieldPopover(
                    shouldDisplayHint: lastNameVerification != .valid,
                    textContent: lastName,
                    backgroundColor: .themeColor(for: .statusFailed),
                    hintContent: { nameVerificationContent(verification: lastNameVerification) }
                )

            Group {
                if isPasswordVisible {
                    TextField("", text: $password ?? "")
                } else {
                    SecureField("", text: $password ?? "")
                }
            }
            .textContentType(.newPassword)
            .focused($focusState, equals: .password)
            .submitLabel(.next)
            .onSubmit { focusState = .confirmPassword }
            .textFieldStyle(
                OutlinedTextFieldStyle(
                    title: "Password",
                    text: password ?? "",
                    hasError: passwordVerification != nil && passwordVerification != .valid,
                    trailingView: Button {
                        withAnimation {
                            isPasswordVisible.toggle()
                        }
                    } label: {
                        Image(isPasswordVisible ? .eyeOpen : .eyeClose)
                            .renderingMode(.template)
                            .foregroundStyle(.themeColor(for: .textPrimary))
                    }
                )
            )
            .textFieldPopover(
                shouldDisplayHint: true,
                textContent: password,
                backgroundColor: .themeColor(for: .hintBackground),
                hintContent: { passwordVerificationContent(verification: passwordVerification) }
            )

            Group {
                if isConfirmPasswordVisible {
                    TextField("", text: $confirmPassword ?? "")
                } else {
                    SecureField("", text: $confirmPassword ?? "")
                }
            }
            .textContentType(.newPassword)
            .focused($focusState, equals: .confirmPassword)
            .submitLabel(.next)
            .onSubmit { focusState = .mobile }
            .textFieldStyle(
                OutlinedTextFieldStyle(
                    title: "Confirm Password",
                    text: confirmPassword ?? "",
                    hasError: confirmPasswordVerification != nil && confirmPasswordVerification != .valid,
                    trailingView: Button {
                        withAnimation {
                            isConfirmPasswordVisible.toggle()
                        }
                    } label: {
                        Image(isConfirmPasswordVisible ? .eyeOpen : .eyeClose)
                            .renderingMode(.template)
                            .foregroundStyle(.themeColor(for: .textPrimary))
                    }
                )
            )
            .textFieldPopover(
                shouldDisplayHint: confirmPasswordVerification != .valid,
                textContent: confirmPassword,
                backgroundColor: .themeColor(for: .statusFailed),
                hintContent: {
                    Group {
                        switch confirmPasswordVerification {
                        case .empty:
                            Text("This field is required.")
                        case .notEqual:
                            Text("Both Password entries are not the same.")
                        case .valid, nil:
                            EmptyView()
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .foregroundStyle(.themeColor(for: .onStatusFailed))
                }
            )

            TextField("", text: $mobile ?? "")
                .numericOnly(text: $mobile)
                .textContentType(.telephoneNumber)
                .keyboardType(.numberPad)
                .focused($focusState, equals: .mobile)
                .toolbar {
                    if focusState == .mobile {
                        ToolbarItemGroup(placement: .keyboard) {
                            Spacer()

                            Button("Done") {
                                focusState = nil
                            }
                        }
                    }
                }
                .textFieldStyle(
                    OutlinedTextFieldStyle(
                        title: "Phone Number",
                        placeholder: "e.g., 9876543210",
                        prefix: "+63",
                        text: mobile ?? "",
                        hasError: mobileVerification != nil && mobileVerification != .valid
                    )
                )
                .textFieldPopover(
                    shouldDisplayHint: mobileVerification != .valid,
                    textContent: mobile,
                    backgroundColor: .themeColor(for: .statusFailed),
                    hintContent: {
                        Group {
                            switch mobileVerification {
                            case .empty:
                                Text("Exclude +63 or 0 (e.g., 9876543210), this field is required.")
                            case .formatError:
                                Text("Exclude +63 or 0 (e.g., 9876543210)")
                            case .valid, nil:
                                EmptyView()
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .foregroundStyle(.themeColor(for: .onStatusFailed))
                    }
                )
                .mmsPopover(isPresented: $showAccountTakenHint) {
                    Group { Text("This Mobile has been registered.") }
                        .presentationBackground(.themeColor(for: .statusWarning))
                        .foregroundStyle(.themeColor(for: .onStatusWarning))
                }
        }
    }

    @ViewBuilder
    private func nameVerificationContent(verification: RegisterFormModel.NameVerification?) -> some View {
        Group {
            switch verification {
            case .empty:
                Text("This field is required.")
            case .formatError:
                Text("Cannot contain full-width English, full/half-width blanks, numbers and symbols")
            case .valid, nil:
                EmptyView()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .foregroundStyle(.themeColor(for: .onStatusFailed))
    }

    @ViewBuilder
    private func passwordVerificationContent(verification: RegisterFormModel.PasswordVerification?) -> some View {
        Group {
            VStack(alignment: .leading) {
                Text("Password Requirements")
                    .themeFont(.headline)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))

                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top) {
                        Text(verbatim: "\u{2022}")
                        Text("Must be 6–12 characters long, using a combination of letters and numbers.")
                            .lineLimit(2, reservesSpace: true)
                    }
                    HStack(alignment: .top) {
                        Text(verbatim: "\u{2022}")
                        Text("Cannot contain the following symbols: #, $, %")
                    }
                }
                .themeFont(.callout)
                .foregroundStyle(passwordVerificationTextStyle(verification: verification))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func passwordVerificationTextStyle(verification: RegisterFormModel.PasswordVerification?) -> ThemeColorShapeStyle {
        switch verification {
        case .formatError:
            .themeColor(for: .statusFailed)
        case .valid:
            .themeColor(for: .statusSuccess)
        case .empty, nil:
            .themeColor(for: .textPrimary)
        }
    }

    @ViewBuilder
    private func agreements() -> some View {
        VStack(spacing: 8) {
            HStack(alignment: .top) {
                Image(isTermsOfUseAgreed ? .checkBoxChecked : .checkBoxUnchecked)
                Text(termsOfUseClickableString()).themeFont(.callout)
            }
            .onTapGesture { isTermsOfUseAgreed = !isTermsOfUseAgreed }

            HStack(alignment: .top) {
                Image(isPrivacyPolicyAgreed ? .checkBoxChecked : .checkBoxUnchecked)
                Text(privacyPolicyClickableString()).themeFont(.callout)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .onTapGesture { isPrivacyPolicyAgreed = !isPrivacyPolicyAgreed }
        }
        .environment(\.openURL, OpenURLAction { url in
            switch url.absoluteString {
            case RegisterFormContent.termsOfUseURL:
                onNavigateToTermsOfUse()
                return .handled
            case RegisterFormContent.privacyPolicyURL:
                onNavigateToPrivacyPolicy()
                return .handled
            default:
                return .systemAction
            }
        })
    }

    private func termsOfUseClickableString() -> AttributedString {
        var attributed =
            try! AttributedString(
                markdown: "I acknowledge that I am at least 21 years old, and have the right and ability to consent to the terms **Terms of Use** herein."
            )

        if let range = attributed.range(of: "Terms of Use") {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].link = URL(string: RegisterFormContent.termsOfUseURL)!
        }

        return attributed
    }

    private func privacyPolicyClickableString() -> AttributedString {
        var attributed = try! AttributedString(markdown: "I have read and agreed to the SportsPlus **Privacy Policy**.")

        if let range = attributed.range(of: "Privacy Policy") {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].link = URL(string: RegisterFormContent.privacyPolicyURL)!
        }

        return attributed
    }
}

#Preview {
    RegisterFormContent(
        otpStatus: nil,
        firstName: .constant(nil),
        firstNameVerification: .valid,
        lastName: .constant(nil),
        lastNameVerification: .valid,
        password: .constant(nil),
        passwordVerification: nil,
        confirmPassword: .constant(nil),
        confirmPasswordVerification: nil,
        mobilePrefix: nil,
        mobile: .constant(nil),
        mobileVerification: nil,
        showAccountTakenHint: .constant(false),
        isFieldsValid: false
    )
    .environment(\.theme, .default)
}

#Preview {
    RegisterFormContent(
        otpStatus: .init(isSmsActive: false, isMailActive: true),
        firstName: .constant(nil),
        firstNameVerification: .valid,
        lastName: .constant(nil),
        lastNameVerification: .valid,
        password: .constant(nil),
        passwordVerification: nil,
        confirmPassword: .constant(nil),
        confirmPasswordVerification: nil,
        mobilePrefix: nil,
        mobile: .constant(nil),
        mobileVerification: nil,
        showAccountTakenHint: .constant(false),
        isFieldsValid: false
    )
    .environment(\.theme, .default)
}

#Preview {
    RegisterFormContent(
        otpStatus: .init(isSmsActive: true, isMailActive: true),
        firstName: .constant(nil),
        firstNameVerification: .valid,
        lastName: .constant(nil),
        lastNameVerification: .valid,
        password: .constant(nil),
        passwordVerification: nil,
        confirmPassword: .constant(nil),
        confirmPasswordVerification: nil,
        mobilePrefix: nil,
        mobile: .constant(nil),
        mobileVerification: nil,
        showAccountTakenHint: .constant(false),
        isFieldsValid: false
    )
    .environment(\.theme, .default)
}
