import Foundation
import KMPNativeCoroutinesAsync
import shared

class AsyncImageCookieManager {
    let networkConfig: NetworkConfig
    let cookieStorage: HTTPCookieStorage
    let ktorClient: Ktor_client_coreHttpClient

    init(networkConfig: NetworkConfig, cookieStorage: HTTPCookieStorage, ktorClient: Ktor_client_coreHttpClient) {
        self.networkConfig = networkConfig
        self.cookieStorage = cookieStorage
        self.ktorClient = ktorClient
    }

    func syncCookies() async throws {
        let domain = networkConfig.host
        let ktorCookies = try await asyncFunction(for: ktorClient.getCookies(urlString: domain))
        for ktorCookie in ktorCookies {
            if let url = URL(string: domain),
               let cookie = HTTPCookie(
                   properties: [
                       .domain: url.host() ?? "",
                       .path: url.path(),
                       .name: ktorCookie.name,
                       .value: ktorCookie.value,
                   ]
               )
            {
                HTTPCookieStorage.shared.setCookie(cookie)
            }
        }
    }
    
    func clearCookies() {
        cookieStorage.cookies?.forEach { cookieStorage.deleteCookie($0) }
    }
}
