import shared
import SwiftUI

extension ChatRoomView {
    struct AdBanner: View {
        let host: String
        let items: [CsAdvertisement]
        let scrollable: Bool
        var timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
        @State private var progress: CGFloat = 0
        @State private var currentIndex = 0

        init(host: String, items: [CsAdvertisement]) {
            self.host = host
            self.items = items
            scrollable = items.count > 1
        }

        var body: some View {
            TabView(selection: $currentIndex) {
                if scrollable {
                    image(items[items.endIndex - 1]).tag(-1)
                }
                ForEach(items.indices, id: \.self) { index in
                    image(items[index])
                        .tag(index)
                }

                if scrollable {
                    image(items[0]).tag(items.count)
                }
            }
            .background(.greyScaleChatWindow)
            .aspectRatio(15 / 4, contentMode: .fit)
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .overlay(alignment: .bottom, content: {
                if scrollable {
                    BannerIndicator(currentIndex: $currentIndex, progress: progress, size: items.count)
                        .padding(12)
                }
            })
            .onReceive(timer) { _ in
                if scrollable {
                    progress += (1 / 50)
                }
            }
            .onChange(of: progress) {
                if progress >= 1, scrollable {
                    withAnimation {
                        if currentIndex < items.count - 1 {
                            currentIndex += 1
                        } else {
                            currentIndex = 0
                        }
                    }
                }
            }
            .onChange(of: currentIndex) {
                if scrollable {
                    if currentIndex == items.count {
                        currentIndex = 0
                    } else if currentIndex == -1 {
                        currentIndex = items.count - 1
                    }
                }
                progress = 0
            }
        }

        @ViewBuilder
        func image(_ item: CsAdvertisement) -> some View {
            ZStack {
                Color.white.opacity(0.2)
                AsyncImage(url: URL(string: host + item.image.path()), content: { image in image.resizable() }, placeholder: {})
                    .scaledToFit()
                    .onTapGesture {
                        if let url = URL(string: item.hyperlink.url) {
                            UIApplication.shared.open(url)
                        }
                    }
            }
        }
    }

    private struct BannerIndicator: View {
        @Binding var currentIndex: Int
        let progress: CGFloat
        let size: Int

        @State var itemWidth: CGFloat = .zero

        var body: some View {
            HStack(spacing: 2) {
                ForEach(0 ..< size, id: \.self) { index in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(.white.opacity(0.2))
                            .frame(height: 2)
                        if currentIndex == index {
                            Rectangle()
                                .fill(Color(UIColor.main1))
                                .frame(width: min(itemWidth * progress, itemWidth), height: 2)
                        }
                    }
                    .overlay {
                        GeometryReader { proxy in
                            Color.clear.onAppear {
                                itemWidth = proxy.size.width
                            }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ChatRoomView.AdBanner(
        host: "",
        items: [
            .init(image: StubImage(), hyperlink: .init(url: "")),
            .init(image: StubImage(), hyperlink: .init(url: "")),
            .init(image: StubImage(), hyperlink: .init(url: "")),
        ]
    )
}

class StubImage: HttpImage {
    let link: String
    init(link: String = "") {
        self.link = link
    }
    func path() -> String {
        link
    }

    func thumbnailPath() -> String {
        link
    }

    var imageId: String = ""
}
