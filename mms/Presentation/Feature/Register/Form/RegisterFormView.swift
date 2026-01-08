import shared
import SwiftUI
import Theming

extension View {
    func registerDestination() -> some View {
        navigationDestination(for: RegisterFormView.Destination.self) { _ in
            RegisterFormView()
                .registerSuccessDestination()
        }
    }
}

struct RegisterFormView: View {
    struct Destination: Hashable {}

    @Environment(\.navigator) private var navigator
    @Environment(\.dismiss) var dismiss
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @Environment(\.configuration) var config

    @State private var model = RegisterFormModel()
    @State private var showAccountTakenHint: Bool = false
    @State private var showUnusualActivityAlert: Bool = false
    @State private var showServiceUnavailableAlert: Bool = false
    @State private var showLimitReached: Bool = false
    @State private var verifyingMobile: String? = nil

    var body: some View {
        RegisterFormContent(
            locale: config.accountLocale,
            timeZone: config.timeZone,
            otpStatus: model.otpStatus,
            branchLocations: model.branchLocations,
            mobilePrefix: model.mobilePrefix,
            showAccountTakenHint: $showAccountTakenHint,
            onSubmit: { firstName, lastName, password, birthday, mobile in
                model.submit(
                    firstName: firstName,
                    lastName: lastName,
                    password: password,
                    birthday: birthday,
                    mobile: mobile
                )
            },
            onPopBack: { dismiss() },
            onNavigateToTermsOfUse: { navigator.append(TermsOfUseScreen.Destination()) },
            onNavigateToPrivacyPolicy: { navigator.append(PrivacyPolicyScreen.Destination()) }
        )
        .taskOnConnect { await model.initialize() }
        .adaptiveSheet(isPresented: Binding(get: { verifyingMobile != nil }, set: { _ in verifyingMobile = nil })) {
            RegisterVerifyOtpView(
                mobile: verifyingMobile ?? "",
                onClose: { verifyingMobile = nil },
                onVerified: {
                    verifyingMobile = nil
                    navigator.append(RegisterSuccessView.Destination())
                },
                onFailed: {
                    verifyingMobile = nil
                    navigator.append(
                        ResultView.Destination(
                            image: .Status.failed,
                            title: "signup_failure_title",
                            message: "signup_failure_content",
                            action: { navigator.popToRoot() }
                        )
                    )
                }
            )
            .interactiveDismissDisabled()
        }
        .alert("common_service_unavailable", isPresented: $showServiceUnavailableAlert) {
            Button("common_confirm") {}
        } message: {
            Text("common_service_unavailable_try_again")
        }
        .alert("common_kindly_remind", isPresented: $showUnusualActivityAlert) {
            Button("common_confirm") { dismiss() }
        } message: {
            Text("signup_unusual_activity")
        }
        .alert("common_kindly_remind", isPresented: $showLimitReached) {
            Button("common_ok") {}
        } message: {
            Text("common_mobile_send_limit \(config.timeZone.offsetFromMidnight())")
        }
        .onConsume(model, handleError) { event in
            switch event {
            case .accountHasBeenCreated:
                showAccountTakenHint = true
            case let .proceedOtpVerification(mobile):
                showToast(
                    .init(
                        image: .Segment.key,
                        content: "common_otp_send_success",
                        type: .general,
                        position: .center
                    )
                )
                verifyingMobile = mobile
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

private enum NameVerification {
    case empty, formatError, valid

    static func verify(_ name: String?) -> NameVerification? {
        guard let name else { return nil }
        if name.isEmpty { return .empty }

        if RealName.companion.validator().validate(name: name) != RealNamePatternVerifyStatus.Pass() {
            return .formatError
        }

        return .valid
    }
}

private enum MobileVerification {
    case empty, formatError, valid

    static func verify(locale: SupportLocale, _ mobile: String?) -> MobileVerification? {
        guard let mobile else { return nil }
        if mobile.isEmpty { return .empty }

        if Account.PhoneCompanion().verify(phone: mobile, locale: locale) != .none {
            return .formatError
        }

        return .valid
    }
}

private struct RegisterFormContent: View {
    private enum Fields: Hashable {
        case firstName, lastName, password, confirmPassword, mobile
    }

    @Environment(\.brandDateFormatter) var formatter
    @Environment(\.calendar) var calendar

    private static let termsOfUseURL = "app://terms"
    private static let privacyPolicyURL = "app://privacy"

    @FocusState private var focusState: Fields?
    @State private var isConfirmLeavingShown: Bool = false
    @State private var isTermsOfUseAgreed = false
    @State private var isPasswordVisible = false
    @State private var isConfirmPasswordVisible = false
    @State private var isPrivacyPolicyAgreed = false
    @State private var password: String?
    @State private var verification: [PasswordValidator.Verification] = []
    @State private var confirmPassword: String?
    @State private var confirmVerification: PasswordValidator.ConfirmVerification?
    @State private var birthday: Date?
    @State private var firstName: String?
    @State private var firstNameVerification: NameVerification?
    @State private var lastName: String?
    @State private var lastNameVerification: NameVerification?
    @State private var mobile: String?
    @State private var mobileVerification: MobileVerification?
    @State private var selectedBranchLocation: PlatformInfo.BranchLocation?

    let locale: SupportLocale
    let timeZone: TimeZone
    let otpStatus: OtpStatus?
    let branchLocations: [PlatformInfo.BranchLocation]?
    let mobilePrefix: String?
    @Binding var showAccountTakenHint: Bool

    var onSubmit: (_ firstName: String, _ lastName: String, _ password: String, _ birthday: Date, _ mobile: String)
        -> Void = { _, _, _, _, _ in }
    var onPopBack: () -> Void = {}
    var onNavigateToTermsOfUse: () -> Void = {}
    var onNavigateToPrivacyPolicy: () -> Void = {}

    var body: some View {
        Scaffold {
            VStack(spacing: 0) {
                Image(.Module.signUp)

                Spacer().height(12)

                Text("common_register")
                    .themeFont(.title)
                    .bold()

                Spacer().height(32)

                LoadingContainer2(otpStatus, branchLocations) { otpStatus, branchLocations in
                    if otpStatus.isSmsActive {
                        formContent(branchLocations: branchLocations)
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
        .onChange(of: branchLocations) {
            if let branchLocations, !branchLocations.isEmpty {
                selectedBranchLocation = branchLocations.first!
            }
        }
        .mmsTopBar(leadingView: { NavigationButton.back { isConfirmLeavingShown = true } })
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
    private func formContent(branchLocations: [PlatformInfo.BranchLocation]) -> some View {
        VStack(spacing: 32) {
            fields(branchLocations: branchLocations)

            agreements()

            Button {
                focusState = nil
                onSubmit(firstName!, lastName!, password!, birthday!, mobile!)
            }
            label: {
                Text("common_continue")
                    .themeFont(.title3)
                    .bold()
                    .padding(12)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.gradient())
            .disabled(!isSubmitEnabled())
        }
    }

    private func isSubmitEnabled() -> Bool {
        firstNameVerification == .valid &&
            lastNameVerification == .valid &&
            verification.contains(.valid) &&
            confirmVerification == .valid &&
            birthday != nil &&
            mobileVerification == .valid &&
            isTermsOfUseAgreed &&
            isPrivacyPolicyAgreed
    }

    @ViewBuilder
    private func fields(branchLocations: [PlatformInfo.BranchLocation]) -> some View {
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
                .onChange(of: firstName) { firstNameVerification = NameVerification.verify(firstName) }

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
                .onChange(of: lastName) { lastNameVerification = NameVerification.verify(lastName) }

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

            let birthdayBinding = Binding {
                if let birthday { formatter.format(birthday, using: .date) } else { "" }
            } set: { _ in }

            TextField("", text: birthdayBinding)
                .textContentType(.birthdate)
                .textFieldStyle(
                    OutlinedTextFieldStyle(
                        title: "kyc_form_existing_account_notice_birthday",
                        text: birthdayBinding.wrappedValue,
                        hasError: false
                    )
                )
                .disabled(true)
                .overlay {
                    DatePicker(
                        selection: $birthday ?? Date(),
                        in: ...calendar.date(byAdding: .year, value: -21, to: Date())!,
                        displayedComponents: .date
                    ) {}
                        .labelsHidden()
                        .colorMultiply(Color.clear)
                        .scaleEffect(CGSize(width: 3.0, height: 1.0))
                        .onChange(of: birthday) {
                            if let date = birthday {
                                birthday = calendar.startOfDay(for: date)
                            }
                        }
                }

            TextField("", text: $mobile ?? "")
                .numericOnly(text: $mobile)
                .textContentType(.telephoneNumber)
                .keyboardType(.numberPad)
                .focused($focusState, equals: .mobile)
                .submitLabel(.done)
                .onSubmit { if isSubmitEnabled() { onSubmit(firstName!, lastName!, password!, birthday!, mobile!) } }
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
                        placeholder: "signup_mobile_placeholder",
                        prefix: mobilePrefix,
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
                .onChange(of: mobile) {
                    mobileVerification = MobileVerification.verify(locale: locale, mobile)
                }

            Menu {
                ForEach(branchLocations) { item in
                    Button {
                        selectedBranchLocation = item
                    } label: {
                        Text("\(item.value)")
                    }
                }
            } label: {
                VStack(alignment: .leading) {
                    Text("signup_branch")
                        .foregroundStyle(.themeColor(for: .textTertiary))
                        .themeFont(.caption)
                    HStack(alignment: .top) {
                        Text(selectedBranchLocation?.value ?? "")
                            .themeFont(.body)
                            .bold()
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .renderingMode(.template)
                    }
                    .foregroundStyle(.themeColor(for: .textPrimary))
                }
                .pickerStyle(.menu)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .frame(minHeight: 58)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.themeColor(for: .background))
                    .shadow(color: .black.opacity(0.25), radius: 1.5, x: 0, y: 1)
                    .shadow(color: .black.opacity(0.5), radius: 1, x: 0, y: 0)
            )

        }
    }

    @ViewBuilder
    private func nameVerificationContent(verification: NameVerification?) -> some View {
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
                Image(isTermsOfUseAgreed ? .CheckBox.solidChecked : .CheckBox.solidUnchecked)
                Text(termsOfUseClickableString()).themeFont(.callout)
            }
            .onTapGesture { isTermsOfUseAgreed = !isTermsOfUseAgreed }

            HStack(alignment: .top) {
                Image(isPrivacyPolicyAgreed ? .CheckBox.solidChecked : .CheckBox.solidUnchecked)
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

extension PlatformInfo.BranchLocation: @retroactive Identifiable {}

#Preview {
    RegisterFormContent(
        locale: Philippines(),
        timeZone: .current,
        otpStatus: nil,
        branchLocations: nil,
        mobilePrefix: nil,
        showAccountTakenHint: .constant(false),
    )
    .environment(\.theme, .default)
}

#Preview {
    RegisterFormContent(
        locale: Philippines(),
        timeZone: .current,
        otpStatus: .init(isSmsActive: false, isMailActive: true),
        branchLocations: [],
        mobilePrefix: nil,
        showAccountTakenHint: .constant(false),
    )
    .environment(\.theme, .default)
}

#Preview {
    RegisterFormContent(
        locale: Philippines(),
        timeZone: .current,
        otpStatus: .init(isSmsActive: true, isMailActive: true),
        branchLocations: [.init(key: "1", value: "T1"), .init(key: "2", value: "T2")],
        mobilePrefix: nil,
        showAccountTakenHint: .constant(false),
    )
    .environment(\.theme, .default)
}
