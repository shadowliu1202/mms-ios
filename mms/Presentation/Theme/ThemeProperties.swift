import Foundation
import Theming

extension ThemeColorStyle {
    static let primary: Self = .init(name: "primary")
    static let buttonPrimary: Self = .init(name: "buttonPrimary")
    static let onButtonPrimary: Self = .init(name: "onButtonPrimary")
    static let buttonSecondary: Self = .init(name: "buttonSecondary")
    static let onButtonSecondary: Self = .init(name: "onButtonSecondary")
    static let textPrimary: Self = .init(name: "textPrimary")
    static let textSecondary: Self = .init(name: "textSecondary")
    static let background: Self = .init(name: "background")
    static let topBarBackground: Self = .init(name: "topBarBackground")
    
}

extension Theme {
    public static let `default`: Theme = .createTheme()
}
