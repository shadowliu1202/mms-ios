import Factory
import SwiftUI
import WebKit

struct SbkScreen: View {
    @Injected(\.networkConfig) var networkConfig
    @Binding var isDrawerOpen: Bool
    @Environment(\.navigator) var navigator
    @Environment(\.backToHome) var backToHome

    var body: some View {
        VStack {
            WebView(url: URL(string: "\(networkConfig.host)sbk")!)
        }
        .menuTopBar(
            onTapLogo: { backToHome() },
            isDrawerOpen: $isDrawerOpen
        )
    }
}

struct WebView: UIViewRepresentable {
    @Injected(\.httpCookieUtils) var httpCookieUtils
    @Injected(\.brandConfiguration) var brandConfiguration
    var url: URL
    func makeUIView(context _: Context) -> WKWebView {
        setupWebView(webView: WKWebView())
    }

    func updateUIView(_ webView: WKWebView, context _: Context) {
        let request = URLRequest(url: url)
        webView.load(request)
    }
}

extension WebView {
    func setupWebView(webView: WKWebView) -> WKWebView {
        let webViewUserAgent = brandConfiguration.userAgent
        webView
            .customUserAgent =
            "Mozilla/5.0 (iPhone; CPU iPhone OS 10_3 like Mac OS X) AppleWebKit/602.1.50 (KHTML, like Gecko) CriOS/56.0.2924.75 Mobile/14E5239e Safari/602.1 \(webViewUserAgent)"
        let webPagePreferences = WKWebpagePreferences()
        webPagePreferences.allowsContentJavaScript = true
        webView.configuration.defaultWebpagePreferences = webPagePreferences
        webView.configuration.allowsInlineMediaPlayback = true
        webView.configuration.dataDetectorTypes = .all
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.isInspectable = true
        Task {
            let cookies = try await httpCookieUtils.getCookies()
            for cookie in cookies {
                if let cookie {
                    await webView.configuration.websiteDataStore.httpCookieStore.setCookie(cookie)
                }
            }
        }
        return webView
    }
}
