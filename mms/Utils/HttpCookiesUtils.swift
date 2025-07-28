
import Foundation
import KMPNativeCoroutinesAsync
import shared

class HttpCookiesUtils {
    let networkConfig: NetworkConfig
    let ktorClient: Ktor_client_coreHttpClient

    init(networkConfig: NetworkConfig, ktorClient: Ktor_client_coreHttpClient) {
        self.networkConfig = networkConfig
        self.ktorClient = ktorClient
    }

    func getCookies() async throws -> [HTTPCookie?] {
        let domain = networkConfig.host
        let url = URL(string: domain)
        guard let url else { return [] }
        let ktorCookies = try await asyncFunction(for: ktorClient.getCookies(urlString: domain))
        return ktorCookies.map { cookie in
            HTTPCookie(
                properties: [
                    .domain: url.host() ?? "",
                    .path: url.path(),
                    .name: cookie.name,
                    .value: cookie.value,
                ]
            )
        }
    }
}
