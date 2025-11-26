import shared
import SwiftUI
import Theming

extension View {
    func registerDestination() -> some View {
        navigationDestination(for: RegisterFormView.Destination.self) { _ in
            RegisterFormView()
                .resultDestination()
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
            mobilePrefix: model.mobilePrefix,
            mobile: $model.mobile,
            mobileVerification: model.mobileVerification,
            showAccountTakenHint: $showAccountTakenHint,
            isFieldsValid: model.isFieldsValid,
            onSubmit: { firstName, lastName, password, mobile in
                model.submit(
                    firstName: firstName,
                    lastName: lastName,
                    password: password,
                    mobile: mobile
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
                            message: "You will be redirected to the SP  homepage in 30 seconds.",
                            action: { navigator.popToRoot() }
                        )
                    )
                },
                onFailed: {
                    isVerifyingMobile = false
                    navigator.append(
                        ResultView.Destination(
                            image: .failure,
                            title: "Account Creation Failed...",
                            message: "Please try to sign-up again after ensuring that your contact info is true and valid.",
                            action: { navigator.popToRoot() }
                        )
                    )
                }
            )
            .presentationCornerRadius(24)
            .interactiveDismissDisabled()
        }
        .alert("common_service_unavailable", isPresented: $showServiceUnavailableAlert) {
            Button("Confirm") {}
        } message: {
            Text("common_service_unavailable_try_again")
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
                showToast(.init(text: "common_otp_send_success"))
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

    @State var password: String?
    @State var verification: [PasswordValidator.Verification] = []
    @State var confirmPassword: String?
    @State var confirmVerification: PasswordValidator.ConfirmVerification?

    let otpStatus: OtpStatus?
    @Binding var firstName: String?
    let firstNameVerification: RegisterFormModel.NameVerification?
    @Binding var lastName: String?
    let lastNameVerification: RegisterFormModel.NameVerification?
    let mobilePrefix: String?
    @Binding var mobile: String?
    let mobileVerification: RegisterFormModel.MobileVerification?
    @Binding var showAccountTakenHint: Bool
    let isFieldsValid: Bool

    var onSubmit: (_ firstName: String, _ lastName: String, _ password: String, _ mobile: String) -> Void = { _, _, _, _ in }
    var onPopBack: () -> Void = {}
    var onNavigateToTermsOfUse: () -> Void = {}
    var onNavigateToPrivacyPolicy: () -> Void = {}

    var body: some View {
        Scaffold {
            VStack(spacing: 0) {
                Image(.signUp)

                Spacer().height(12)

                Text("common_register")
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
            "common_confirm_leaving_title",
            isPresented: $isConfirmLeavingShown,
            titleVisibility: .visible
        ) {
            Button("common_leave", role: .destructive) { onPopBack() }
        } message: {
            Text("common_confirm_leaving_description")
        }
    }

    @ViewBuilder
    private func formContent() -> some View {
        let isSubmitEnabled = isFieldsValid &&
            verification.contains(.valid) &&
            confirmVerification == .valid &&
            isTermsOfUseAgreed &&
            isPrivacyPolicyAgreed

        VStack(spacing: 32) {
            fields()

            agreements()

            Button {
                focusState = nil
                onSubmit(firstName!, lastName!, password!, mobile!)
            }
            label: {
                Text("common_continue")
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
                        title: "common_first_name",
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
                        title: "common_last_name",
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

            ConfirmPasswordTextField(
                confirmPassword: $confirmPassword,
                verification: confirmVerification
            )
            .focused($focusState, equals: .confirmPassword)
            .submitLabel(.next)
            .onSubmit { focusState = .mobile }
            .onChange(of: confirmPassword) { confirmVerification = PasswordValidator.validateMatch(password, confirmPassword) }

            TextField("", text: $mobile ?? "")
                .numericOnly(text: $mobile)
                .textContentType(.telephoneNumber)
                .keyboardType(.numberPad)
                .focused($focusState, equals: .mobile)
                .toolbar {
                    if focusState == .mobile {
                        ToolbarItemGroup(placement: .keyboard) {
                            Spacer()

                            Button("common_done") {
                                focusState = nil
                            }
                        }
                    }
                }
                .textFieldStyle(
                    OutlinedTextFieldStyle(
                        title: "common_phone_number",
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
                                Text("signup_mobile_hint_003")
                            case .formatError:
                                Text("signup_mobile_hint_001")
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
                    Group { Text("signup_signup_025") }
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
                Text("common_field_must_fill")
            case .formatError:
                Text("signup_name_hint_001")
            case .valid, nil:
                EmptyView()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .foregroundStyle(.themeColor(for: .onStatusFailed))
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
        var attributed = AttributedString(localized: "signup_agreement_001")

        if let range = attributed.range(of: String(localized: "signup_terms_001")) {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].link = URL(string: RegisterFormContent.termsOfUseURL)!
        }

        return attributed
    }

    private func privacyPolicyClickableString() -> AttributedString {
        var attributed = AttributedString(localized: "signup_agreement_002")

        if let range = attributed.range(of: String(localized: "signup_terms_002")) {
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
        mobilePrefix: nil,
        mobile: .constant(nil),
        mobileVerification: nil,
        showAccountTakenHint: .constant(false),
        isFieldsValid: false
    )
    .environment(\.theme, .default)
}
