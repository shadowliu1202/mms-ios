import Theming

extension Theme {
    static func createTheme() -> Theme {
        let colors: Theme.ColorMap = [
            .primary: ThemeColor(lightColor: .primaryDefault, darkColor: .primaryDefault),
            .onPrimary: ThemeColor(lightColor: .onPrimaryDefault, darkColor: .onPrimaryDefault),
            .gradientButtonStart: .init(lightColor: .buttonGradientStart, darkColor: .buttonGradientStart),
            .gradientButtonEnd: .init(lightColor: .buttonGradientEnd, darkColor: .buttonGradientEnd),
            .onGradientButton: .init(lightColor: .onButtonGradient, darkColor: .onButtonGradient),
            .buttonPrimary: ThemeColor(lightColor: .primary, darkColor: .primary),
            .onButtonPrimary: ThemeColor(lightColor: .white, darkColor: .white),
            .buttonSecondary: ThemeColor(lightColor: .white, darkColor: .white),
            .onButtonSecondary: ThemeColor(lightColor: .white, darkColor: .white),
            .textPrimary: ThemeColor(lightColor: .primary, darkColor: .textPrimary),
            .textSecondary: ThemeColor(lightColor: .primary, darkColor: .textPrimary),
            .background: ThemeColor(lightColor: .white, darkColor: .greyScaleDefault),
            .topBarBackground: ThemeColor(lightColor: .white, darkColor: .greyScaleDefault.opacity(0.9)),
            .border: ThemeColor(lightColor: .clear, darkColor: .clear)
        ]
        let fonts: Theme.FontMap = [
            .largeTitle: .system(size: 32),
            .title: .system(size: 28),
            .title2: .system(size: 24),
            .title3: .system(size: 20),
            .headline: .system(size: 18),
            .subheadline: .system(size: 16),
            .body: .system(size: 16),
            .callout: .system(size: 14),
            .footnote: .system(size: 12),
            .caption: .system(size: 12),
            .caption2: .system(size: 10),
        ]
        return Theme(name: "Default", colors: colors, fonts: fonts)
    }
}
