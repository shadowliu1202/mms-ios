import CocoaLumberjackSwift
import Factory
import shared
import SwiftUI
import WebKit

extension View {
    func withdrawalAuthSheet(
        item: Binding<WithdrawalDto.ChannelThirdParty?>,
        onSuccess: @escaping (WithdrawalDto.ChannelThirdParty) -> Void,
        onFailure: @escaping () -> Void,
    ) -> some View {
        sheet(item: item) { item in
            WithdrawalAuthorizeWebView(
                channel: item,
                onSuccess: { onSuccess(item) },
                onFailure: { onFailure() }
            )
        }
    }
}

extension WithdrawalDto.ChannelThirdParty: @retroactive Identifiable {
    public var id: String { uniqueId }
}

struct WithdrawalAuthorizeWebView: UIViewRepresentable {
    private static let successURLFragment: String = "success"
    private static let failureURLFragment: String = "failure"
    @Injected(\.networkConfig) var networkConfig
    @Injected(\.httpCookieUtils) var httpCookieUtils
    @Injected(\.brandConfiguration) var brandConfiguration

    let channel: WithdrawalDto.ChannelThirdParty
    var onSuccess: () -> Void
    var onFailure: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self, host: networkConfig.host)
    }

    func makeUIView(context: Context) -> WKWebView {
        setupWebView(webView: WKWebView(), context: context)
    }

    func updateUIView(_ uiView: WKWebView, context _: Context) {
        let request =
            URLRequest(url: .init(
                string: networkConfig.host +
                    "view/withdrawal/authorize?ProviderAccountId=\(channel.config.accountId)&SuccessCallbackUrl=/\(WithdrawalAuthorizeWebView.successURLFragment)&FailCallbackUrl=/\(WithdrawalAuthorizeWebView.failureURLFragment)"
            )!)

        uiView.load(request)
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WithdrawalAuthorizeWebView
        var host: String

        init(_ parent: WithdrawalAuthorizeWebView, host: String) {
            self.parent = parent
            self.host = host
        }

        func webView(_: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void)
        {
            if let urlString = navigationAction.request.url?.absoluteString {
                print("URL navigate to: \(urlString)")

                if urlString.contains(host + successURLFragment) {
                    parent.onSuccess()
                    decisionHandler(.cancel)
                    return
                } else if urlString.contains(host + failureURLFragment) {
                    parent.onFailure()
                    decisionHandler(.cancel)
                    return
                }
            }

            decisionHandler(.allow)
        }
    }

    func setupWebView(webView: WKWebView, context: Context) -> WKWebView {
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
        webView.navigationDelegate = context.coordinator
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
