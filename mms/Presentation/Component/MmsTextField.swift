import SwiftUI
import Theming

struct MmsTextField<Content: View>: View {
    @Binding var value: String
    let label: LocalizedStringKey
    @ViewBuilder let badge: () -> Content
    let placeholder: LocalizedStringKey?
    let prefix: String?
    let hint: LocalizedStringKey?
    let error: LocalizedStringKey?
    let isSecureField: Bool

    @State var showSecureContent: Bool = false
    @FocusState var isSecureFieldFocused: Bool
    @FocusState var isTextFieldFocused: Bool

    @Environment(\.isEnabled) var isEnabled

    init(
        value: Binding<String>,
        label: LocalizedStringKey,
        @ViewBuilder badge: @escaping () -> Content = { EmptyView() },
        placeholder: LocalizedStringKey? = nil,
        prefix: String? = nil,
        hint: LocalizedStringKey? = nil,
        error: LocalizedStringKey? = nil,
        isSecureField: Bool = false
    ) {
        _value = value
        self.label = label
        self.badge = badge
        self.placeholder = placeholder
        self.prefix = prefix
        self.hint = hint
        self.error = error
        self.isSecureField = isSecureField
    }

    var body: some View {
        let placeholder: Text? = if let placeholder { Text(placeholder).foregroundColor(.textPrimary) } else { nil }
        let field: any View = if isSecureField, !showSecureContent {
            SecureField("", text: $value, prompt: placeholder)
                .focused($isSecureFieldFocused)
                .onAppear(perform: {
                    isSecureFieldFocused = isTextFieldFocused
                })

        } else {
            TextField("", text: $value, prompt: placeholder)
                .focused($isTextFieldFocused)
                .onAppear(perform: {
                    isTextFieldFocused = isSecureFieldFocused
                })
        }
        AnyView(field)
            .font(.system(size: 16))
            .foregroundStyle(isEnabled ? .greyScaleWhite : .textPrimary)
            .textFieldStyle(MmsTextFieldStyle(
                label: label,
                badge: badge,
                hint: hint,
                error: error,
                prefix: prefix,
                isSecureField: isSecureField,
                showSecureContent: $showSecureContent
            ))
    }
}

private struct MmsTextFieldStyle<Content: View>: TextFieldStyle {
    let label: LocalizedStringKey
    @ViewBuilder let badge: () -> Content
    let hint: LocalizedStringKey?
    let error: LocalizedStringKey?
    let prefix: String?
    let isSecureField: Bool

    @Binding var showSecureContent: Bool
    @FocusState var isFocused: Bool
    @Environment(\.isEnabled) var isEnabled

    func _body(configuration: TextField<Self._Label>) -> some View {
        let foregroundStyle: Color = .textPrimary

        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 4) {
                            Text(label)
                                .font(.system(size: 14))
                                .foregroundStyle(foregroundStyle)
                            badge()
                        }
                        HStack(alignment: .center, spacing: 4) {
                            if let prefix {
                                Text(prefix)
                                    .font(.system(size: 16))
                                    .foregroundStyle(isEnabled ? .greyScaleWhite : .textPrimary)
                            }
                            configuration.focused($isFocused)
                        }
                    }

                    if isSecureField {
                        Image(showSecureContent ? .eyeOpen : .eyeClose)
                            .padding(8)
                            .onTapGesture { showSecureContent.toggle() }
                    }
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 12)
            .textFieldShape(isFocused: isFocused, isRoundedBottomCorners: error == nil)

            if let error {
                Divider()
                    .frame(height: 2)
                    .background(.alert)
                Spacer().frame(height: 4)
                Text(error)
                    .font(.system(size: 14))
                    .foregroundStyle(.alert)
            } else if let hint {
                Spacer().frame(height: 4)
                Text(hint)
                    .font(.system(size: 14))
                    .foregroundStyle(.textPrimary)
            }
        }
        .onTapGesture { isFocused = true }
    }
}

enum FieldHintState: Equatable {
    case general, error(LocalizedStringKey), success
}

struct ConfirmPasswordField: View {
    @Binding var password: String
    @Binding var confirmPassword: String

    let hintState: FieldHintState

    @State var showSecureContent: Bool = false
    @FocusState var isFirstSecureFieldFocused: Bool
    @FocusState var isFirstTextFieldFocused: Bool
    @FocusState var isSecondSecureFieldFocused: Bool
    @FocusState var isSecondTextFieldFocused: Bool

    init(
        password: Binding<String>,
        confirmPassword: Binding<String>,
        hintState: FieldHintState,
        isSecureField _: Bool = false
    ) {
        _password = password
        _confirmPassword = confirmPassword
        self.hintState = hintState
    }

    var body: some View {
        let firstField: any View = if !showSecureContent {
            SecureField("", text: $password, prompt: Text("account_new_password_placeholder").foregroundColor(.textPrimary))
                .focused($isFirstSecureFieldFocused)
                .onAppear { isFirstSecureFieldFocused = isFirstTextFieldFocused }
        } else {
            TextField("", text: $password, prompt: Text("account_new_password_placeholder").foregroundColor(.textPrimary))
                .focused($isFirstTextFieldFocused)
                .onAppear { isFirstTextFieldFocused = isFirstSecureFieldFocused }
        }
        let secondField: any View = if !showSecureContent {
            SecureField("", text: $confirmPassword, prompt: Text("account_confirm_password_placeholder").foregroundColor(.textPrimary))
                .focused($isSecondSecureFieldFocused)
                .onAppear { isSecondSecureFieldFocused = isSecondTextFieldFocused }
        } else {
            TextField("", text: $confirmPassword, prompt: Text("account_confirm_password_placeholder").foregroundColor(.textPrimary))
                .focused($isSecondTextFieldFocused)
                .onAppear { isSecondTextFieldFocused = isSecondSecureFieldFocused }
        }

        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 0) {
                AnyView(firstField)
                    .font(.system(size: 16))
                    .foregroundStyle(.greyScaleWhite)
                    .textFieldStyle(
                        ConfirmPasswordFieldStyle(
                            label: "common_password",
                            showSecureContentToggle: true,
                            isOtherFocused: isSecondTextFieldFocused || isSecondSecureFieldFocused,
                            showSecureContent: $showSecureContent
                        )
                    )

                Spacer().frame(height: 8)
                Rectangle().fill(.greyScaleDivider).frame(height: 1)

                Spacer().frame(height: 8)

                AnyView(secondField)
                    .font(.system(size: 16))
                    .foregroundStyle(.greyScaleWhite)
                    .textFieldStyle(
                        ConfirmPasswordFieldStyle(
                            label: "common_password_2",
                            showSecureContentToggle: false,
                            isOtherFocused: isFirstTextFieldFocused || isFirstSecureFieldFocused,
                            showSecureContent: $showSecureContent
                        )
                    )
            }
            .textContentType(.newPassword)
            .keyboardType(.asciiCapable)
            .autocapitalization(.none)
            .padding(.vertical, 12)
            .padding(.horizontal, 12)
            .textFieldShape(
                isFocused: isFirstSecureFieldFocused ||
                    isFirstTextFieldFocused ||
                    isSecondSecureFieldFocused ||
                    isSecondTextFieldFocused,
                isRoundedBottomCorners: hintState == FieldHintState.general
            )

            switch hintState {
            case .general:
                Spacer().frame(height: 4)
                Text("account_password_hint")
                    .font(.system(size: 14))
                    .foregroundStyle(.textPrimary)
            case let .error(key):
                Divider()
                    .frame(height: 2)
                    .background(.alert)
                Spacer().frame(height: 4)
                Text(key)
                    .font(.system(size: 14))
                    .foregroundStyle(.alert)
            case .success:
                Divider()
                    .frame(height: 2)
                    .background(.green)
                Spacer().frame(height: 4)
                Text("account_correct_password")
                    .font(.system(size: 14))
                    .foregroundStyle(.green)
            }
        }
    }
}

private struct ConfirmPasswordFieldStyle: TextFieldStyle {
    let label: LocalizedStringKey
    let showSecureContentToggle: Bool
    let isOtherFocused: Bool
    @Binding var showSecureContent: Bool
    @FocusState var isFocused: Bool

    func _body(configuration: TextField<Self._Label>) -> some View {
        let foregroundStyle: Color = .textPrimary//if isFocused || isOtherFocused { .inputFocus } else { .inputDefault }

        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label)
                            .font(.system(size: 14))
                            .foregroundStyle(foregroundStyle)

                        HStack(alignment: .center, spacing: 4) {
                            configuration.focused($isFocused)
                        }
                    }

                    if showSecureContentToggle {
                        Image(showSecureContent ? .eyeOpen : .eyeClose)
                            .padding(8)
                            .onTapGesture { showSecureContent.toggle() }
                    }
                }
            }
        }
        .onTapGesture { isFocused = true }
    }
}

private var radius: CGFloat = 6
private extension View {
    func textFieldShape(isFocused: Bool, isRoundedBottomCorners: Bool) -> some View {
        let backgroundColor: Color = if isFocused { .inputFocus } else { .inputDefault }
        let backgroundShape: any Shape = if isRoundedBottomCorners {
            .rect(cornerRadius: radius)
        } else {
            .rect(
                topLeadingRadius: radius,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: radius
            )
        }
        return background(backgroundColor)
            .clipShape(AnyShape(backgroundShape))
    }
}

#Preview {
    MmsTextField(value: .constant(""), label: "Preview")
        .environment(\.theme, .default)
        .preferredColorScheme(.dark)
}

#Preview("ConfirmPasswordField") {
    ConfirmPasswordField(
        password: .constant(""),
        confirmPassword: .constant(""),
        hintState: .general
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
