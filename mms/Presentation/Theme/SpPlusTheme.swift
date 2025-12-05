import Foundation
import Theming
import SwiftUI

extension Theme {
    private static let FONT_NAME = "Roboto"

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
            .onButtonSecondary: ThemeColor(lightColor: .textPrimary, darkColor: .textPrimary),
            .textPrimary: ThemeColor(lightColor: .textPrimary, darkColor: .textPrimary),
            .textSecondary: ThemeColor(lightColor: .textPrimary, darkColor: .textPrimary),
            .textTertiary: ThemeColor(lightColor: .textTertiary, darkColor: .textTertiary),
            .background: ThemeColor(lightColor: .white, darkColor: .white),
            .topBarBackground: ThemeColor(lightColor: .white.opacity(0.9), darkColor: .white.opacity(0.9)),
            .border: ThemeColor(lightColor: .border, darkColor: .border),
            .statusGeneral: ThemeColor(lightColor: .statusGeneral, darkColor: .statusGeneral),
            .onStatusGeneral: ThemeColor(lightColor: .onStatusGeneral, darkColor: .onStatusGeneral),
            .statusFailed: ThemeColor(lightColor: .statusFailed, darkColor: .statusFailed),
            .onStatusFailed: ThemeColor(lightColor: .onStatusFailed, darkColor: .onStatusFailed),
            .statusWarning: ThemeColor(lightColor: .statusWarning, darkColor:.statusWarning),
            .onStatusWarning: ThemeColor(lightColor: .onStatusWarning, darkColor: .onStatusWarning),
            .statusSuccess: ThemeColor(lightColor: .statusSuccess, darkColor:.statusSuccess),
            .onStatusSuccess: ThemeColor(lightColor: .onStatusSuccess, darkColor: .onStatusSuccess),
            .statusInfo: ThemeColor(lightColor: .statusInfo, darkColor: .statusInfo),
            .onStatusInfo: ThemeColor(lightColor: .onStatusInfo, darkColor: .onStatusInfo),
            .hintBackground: ThemeColor(lightColor: .hintBackground, darkColor: .hintBackground)
        ]
        let fonts: Theme.FontMap = [
            .largeTitle: .custom(FONT_NAME, size: 32, relativeTo: .largeTitle),
            .title: .custom(FONT_NAME, size: 28, relativeTo: .title),
            .title2: .custom(FONT_NAME, size: 24, relativeTo: .title2),
            .title3: .custom(FONT_NAME, size: 20, relativeTo: .title3),
            .headline: .custom(FONT_NAME, size: 18, relativeTo: .headline),
            .subheadline: .custom(FONT_NAME, size: 16, relativeTo: .subheadline),
            .body: .custom(FONT_NAME, size: 16, relativeTo: .body),
            .callout: .custom(FONT_NAME, size: 14, relativeTo: .callout),
            .footnote: .custom(FONT_NAME, size: 12, relativeTo: .footnote),
            .caption: .custom(FONT_NAME, size: 12, relativeTo: .caption),
            .caption2: .custom(FONT_NAME, size: 10, relativeTo: .caption2),
        ]
        return Theme(name: "Default", colors: colors, fonts: fonts)
    }
}
