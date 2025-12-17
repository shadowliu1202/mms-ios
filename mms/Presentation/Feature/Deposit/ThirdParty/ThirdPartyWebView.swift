import SwiftUI
import Foundation

extension View {
    func thirdPartyWebViewDestination() -> some View {
        navigationDestination(for: ThirdPartyWebView.Destination.self) { destination in
            ThirdPartyWebView(url: destination.url)
        }
    }
}

struct ThirdPartyWebView: View {
    struct Destination: Hashable {
        let url: URL
    }
    @Environment(\.navigator) var navigator
    
    let url: URL
    
    var body: some View {
        WebView(url: url)
            .topBar(leadingView: { NavigationButton.close { navigator.popBack(2) } })
    }
}

#Preview {
    ThirdPartyWebView(url: .init(string: "https://www.google.com")!)
}
