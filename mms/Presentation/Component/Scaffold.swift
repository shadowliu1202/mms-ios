import SwiftUI

struct Scaffold<Content: View>: View {
    let isScrollable: Bool
    let content: Content

    init(isScrollable: Bool = true, @ViewBuilder content: () -> Content) {
        self.isScrollable = isScrollable
        self.content = content()
    }

    var body: some View {
        let content = content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

        (isScrollable ? AnyView(ScrollView { content }) : AnyView(content))
            .mmsBackgroundColor()
    }
}
