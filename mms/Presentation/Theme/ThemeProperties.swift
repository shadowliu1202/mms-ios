import Foundation
import Theming

extension ThemeColorStyle {
    static let primary: Self = .init(name: "primary")
    static let onPrimary: Self = .init(name: "onPrimary")
    static let gradientButtonStart: Self = .init(name: "gradientButtonStart")
    static let gradientButtonEnd: Self = .init(name: "gradientButtonEnd")
    static let onGradientButton: Self = .init(name: "onGradientButton")
    static let buttonPrimary: Self = .init(name: "buttonPrimary")
    static let onButtonPrimary: Self = .init(name: "onButtonPrimary")
    static let buttonSecondary: Self = .init(name: "buttonSecondary")
    static let onButtonSecondary: Self = .init(name: "onButtonSecondary")
    static let textPrimary: Self = .init(name: "textPrimary")
    static let textSecondary: Self = .init(name: "textSecondary")
    static let textTertiary: Self = .init(name: "textTertiary")
    static let background: Self = .init(name: "background")
    static let topBarBackground: Self = .init(name: "topBarBackground")
    static let border: Self = .init(name: "border")
    static let statusGeneral: Self = .init(name: "statusGeneral")
    static let onStatusGeneral: Self = .init(name: "onStatusGeneral")
    static let statusFailed: Self = .init(name: "statusFailed")
    static let onStatusFailed: Self = .init(name: "onStatusFailed")
    static let statusWarning: Self = .init(name: "statusWarning")
    static let onStatusWarning: Self = .init(name: "onStatusWarning")
    static let statusSuccess: Self = .init(name: "statusSuccess")
    static let onStatusSuccess: Self = .init(name: "onStatusSuccess")
    static let statusInfo: Self = .init(name: "statusInfo")
    static let onStatusInfo: Self = .init(name: "onStatusInfo")
    static let hintBackground: Self = .init(name: "hintBackground")
    
}

extension Theme {
    public static let `default`: Theme = .createTheme()
}
