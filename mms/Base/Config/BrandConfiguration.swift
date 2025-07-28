import Foundation
import shared

struct BrandConfiguration {
    static let OTP_RESENT_INTERVAL_SECONDS: TimeInterval = 240.0

    let buildEnvironment: BuildEnvironment
    let defaultLocale: SupportLocale
    let apiHosts: [String]
    let downloadHosts: [String]
    let webHosts: [String]
    let userAgent: String
}
