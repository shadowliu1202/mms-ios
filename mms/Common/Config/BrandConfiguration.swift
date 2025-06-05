import Foundation
import shared

struct BrandConfiguration {
    static let OTP_RESENT_INTERVAL_SECONDS: TimeInterval = 240.0
    
    let buildEnvironment: BuildEnvironment
    let defaultLocale: SupportLocale
    let apiHosts: [String]
    let downloadHosts: [String]
    let webHosts: [String]

    init(
        buildEnvironment: BuildEnvironment,
        defaultLocale: SupportLocale,
        apiHosts: [String], 
        downloadHosts: [String],
        webHosts: [String]
    ) {
        self.buildEnvironment = buildEnvironment
        self.defaultLocale = defaultLocale
        self.apiHosts = apiHosts
        self.downloadHosts = downloadHosts
        self.webHosts = webHosts
    }
}
