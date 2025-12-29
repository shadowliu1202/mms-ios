import SafariServices
import SwiftUI

extension View {
    func safariSheet(_ argument: Binding<SafariView.Argument?>) -> some View {
        sheet(item: argument) { item in
            SafariView(url: item.url)
        }
    }
}

struct SafariView: UIViewControllerRepresentable {
    struct Argument: Identifiable {
        let id :String
        let url: URL
        init(url: String) {
            self.id = url
            self.url = .init(string: url)!
        }
    }

    let url: URL

    func makeUIViewController(context _: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_: SFSafariViewController, context _: Context) {}
}
