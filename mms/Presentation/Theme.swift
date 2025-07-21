import Theming

extension ThemeColorStyle {
    /// A style for primary labels
    static let primaryLabel: Self = .init(name: "primaryLabel")
    static let background: Self = .init(name: "background")
    static let barBackground: Self = .init(name: "barBackground")
    // Define additional styles as needed
}

// MARK: - Available Themes

extension Theme {
    public static let `default`: Theme = .createDefaultTheme()
}

// MARK: - Theme Creation

extension Theme {
    private static func createDefaultTheme() -> Theme {
        let colors: Theme.ColorMap = [
            .primaryLabel: ThemeColor(lightColor: .primary, darkColor: .textPrimary),
            .background: ThemeColor(lightColor: .white, darkColor: .greyScaleDefault),
            .barBackground: ThemeColor(lightColor: .white, darkColor: .greyScaleDefault.opacity(0.9))
        ]
        return Theme(name: "Default", colors: colors)
    }
}
