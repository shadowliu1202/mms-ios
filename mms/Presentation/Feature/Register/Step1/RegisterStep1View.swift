import shared
import SwiftUI
import Theming

extension View {
    func registerDestination() -> some View {
        navigationDestination(for: RegisterStep1View.Destination.self) { _ in
            RegisterStep1View()
                .registerStep2Destination()
                .registerStep3EmailDestination()
                .registerStep3MobileDestination()
        }
    }
}

struct RegisterStep1View: View {
    struct Destination: Hashable {}

    @AppStorage(UserDefaults.playerLocale) private var localeString: String = SupportLocaleCompanion().list().first!.cultureCode
    @Environment(\.navigator) private var navigator

    var body: some View {
        RegisterStep1Content(
            activeLocales: SupportLocaleCompanion().list(),
            currentLocale: SupportLocaleCompanion().create(language: localeString),
            onNavToStep2: { navigator.append(RegisterStep2Route.Destination()) },
            onLocaleSelect: { locale in localeString = locale.cultureCode },
            moveToTerms: { navigator.append(TermsOfUseScreen.Destination()) }
        )
    }
}

private struct RegisterStep1Content: View {
    let activeLocales: [SupportLocale]
    let currentLocale: SupportLocale
    let onNavToStep2: () -> Void
    let onLocaleSelect: (SupportLocale) -> Void
    let moveToTerms: () -> Void

    @State private var isTipsShown: Bool = false

    var body: some View {
        LandingViewScaffold(items: [.cs()]) {
            VStack(spacing: 0) {
                Text("register_step1_title_1")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .font(.system(size: 14, weight: .medium))
                HStack {
                    Text("register_step1_title_2")
                        .font(.system(size: 24, weight: .semibold))

                    Image(.tips)
                        .onTapGesture {
                            isTipsShown = true
                        }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer().frame(height: 30)

                VStack(spacing: 12) {
                    ForEach(activeLocales.map(\.cultureCode), id: \.self) { cultureCode in
                        let locale = SupportLocaleCompanion().create(language: cultureCode)
                        LocaleItem(
                            key: optionDisplayText(by: locale),
                            isSelected: currentLocale.cultureCode == cultureCode,
                            action: { onLocaleSelect(locale) }
                        )
                    }
                }

                Spacer().frame(height: 40)

                Button(
                    action: onNavToStep2,
                    label: {
                        HStack(spacing: 0) {
                            Text("common_next")
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                    }
                )
                .buttonStyle(.fill)

                Spacer().frame(height: 24)

                Text("register_step1_tips_1")
                    .multilineTextAlignment(.center)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.textSecondary)

                Spacer().frame(height: 8)

                Text("register_step1_tips_1_highlight")
                    .multilineTextAlignment(.center)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.primaryDefault)
                    .onTapGesture {
                        moveToTerms()
                    }
            }
            .padding(.horizontal, 30)
        }
        .mmsDialog(
            isPresented: isTipsShown,
            title: "common_tip_title_warm",
            content: "common_tip_content_bind",
            confirmAction: .init(
                text: "common_confirm",
                onTrigger: { isTipsShown = false }
            )
        )
    }

    @ViewBuilder
    private func LocaleItem(key: LocalizedStringKey, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: { action() }, label: {
            HStack {
                Text(key)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(isSelected ? .greyScaleWhite : .textPrimary)
                Spacer()
                if isSelected {
                    Image(.singleSelectionSelected)
                } else {
                    Image(.singleSelectionUnselected)
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 18)
        })
        .background(isSelected ? .inputFocus : .inputDefault)
        .cornerRadius(8)
    }

    private func optionDisplayText(by locale: SupportLocale) -> LocalizedStringKey {
        switch onEnum(of: locale) {
        case .china:
            "register_language_option_chinese"
        case .vietnam:
            "register_language_option_vietnam"
        }
    }
}

struct RegisterStep1View_Previews: PreviewProvider {
    static var previews: some View {
        RegisterStep1Content(
            activeLocales: [China(), Vietnam()],
            currentLocale: Vietnam(),
            onNavToStep2: {},
            onLocaleSelect: { _ in },
            moveToTerms: {}
        )
        .environment(\.locale, .init(identifier: "vi-vn"))
        .environment(\.theme, .default)
        .preferredColorScheme(.dark)
    }
}
