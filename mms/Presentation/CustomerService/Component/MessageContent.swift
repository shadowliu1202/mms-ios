import Photos
import shared
import SwiftUI

extension ChatMessagesView {
    struct MessageContent: View {
        let host: String
        let message: CustomerServiceDTO.ChatMessage

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(composeContentViews(message: message).enumerated()), id: \.offset) { _, view in
                    view
                }
            }
        }

        func composeContentViews(message: CustomerServiceDTO.ChatMessage) -> [AnyView] {
            var views: [AnyView] = []
            var tempText: Text? = nil

            for content in message.contents {
                switch content.type {
                case .text:
                    if let previousText = tempText {
                        tempText = previousText + text(content.text, content.textAttributes)
                    } else {
                        tempText = text(content.text, content.textAttributes)
                    }

                case .image:
                    if let previousText = tempText {
                        views.append(AnyView(previousText))
                        tempText = nil
                    }

                    views.append(AnyView(image(isLocalImage: message.isProcessing, url: content.image?.path() ?? "")))
                }
            }

            if let previousText = tempText {
                views.append(AnyView(previousText))
            }

            return views
        }

        @ViewBuilder
        func image(isLocalImage: Bool, url: String) -> some View {
            if isLocalImage {
                Image(uiImage: getAssetThumbnail(identifier: url))
                    .resizable()
                    .scaledToFit()
            } else {
                AsyncImage(
                    url: .init(string: host + url),
                    content: { image in image.resizable().scaledToFit() },
                    placeholder: { ProgressView() }
                )
            }
        }

        func getAssetThumbnail(identifier: String) -> UIImage {
            let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [identifier], options: nil)
            let asset = fetchResult.object(at: 0)
            let manager = PHImageManager.default()
            let option = PHImageRequestOptions()
            var thumbnail = UIImage()
            option.isSynchronous = true
            manager.requestImage(
                for: asset,
                targetSize: .init(),
                contentMode: .aspectFit,
                options: option,
                resultHandler: { result, _ in thumbnail = result! }
            )
            return thumbnail
        }

        func text(_ text: String, _ attributes: Attributes?) -> Text {
            var attributedString: AttributedString
            if let link = attributes?.link {
                attributedString = try! AttributedString(markdown: "[\(text)](\(link))")
                let linkRange = attributedString.range(of: text)!
                attributedString[linkRange].underlineStyle = Text.LineStyle(pattern: .solid)
                attributedString[linkRange].foregroundColor = .primaryDefault
            } else {
                attributedString = AttributedString(text)
            }
            return Text(attributedString)
                .bold(attributes?.bold?.boolValue ?? false)
                .italic(attributes?.italic?.boolValue ?? false)
                .underline(attributes?.underline?.boolValue ?? false)
        }
    }
}

#Preview {
    ChatMessagesView.MessageContent(
        host: "",
        message: .init(
            id: "",
            speaker: .init(type: .cs, name: ""),
            createTime: KInstant.companion.DISTANT_FUTURE,
            contents: [.init(id: "", type: .text, text: "test", textAttributes: nil, image: nil)],
            isProcessing: false
        )
    )
}
