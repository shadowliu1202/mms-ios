import SwiftUI

extension ChatMessagesView {
    struct ChatContainer: View {
        enum Position {
            case left, right
        }

        @Environment(\.brandDateFormatter) var formatter
        @State var maxContentSize: CGFloat = 0

        let datetime: KInstant?
        let type: Position
        let content: () -> any View

        init(datetime: KInstant?, type: Position, @ViewBuilder content: @escaping () -> any View) {
            self.datetime = datetime
            self.type = type
            self.content = content
        }

        var body: some View {
            VStack(alignment: alignment.horizontal, spacing: 0) {
                if let datetime {
                    Text(formatter.format(datetime, using: .time))
                        .font(.system(size: 12))
                        .foregroundStyle(.textPrimary)
                        .padding(.horizontal, 4)
                }
                Spacer().frame(height: 4)
                ZStack(alignment: alignment) {
                    AnyView(content())
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 16).fill(backgroundColor))

                    Image(image)
                        .alignmentGuide(type == .right ? .trailing : .leading) {
                            type == .right ? $0[.trailing] + horizontalOffset : $0[.leading] + horizontalOffset
                        }
                        .alignmentGuide(.bottom) { $0[.bottom] - 5 }
                }
            }
            .frame(maxWidth: maxContentSize, alignment: alignment)
            .frame(maxWidth: .infinity, alignment: alignment)
            .overlay {
                GeometryReader { proxy in
                    Color.clear.onAppear {
                        maxContentSize = proxy.size.width * 0.7
                    }
                }
            }
        }

        private var alignment: Alignment {
            switch type {
            case .left:
                .bottomLeading
            case .right:
                .bottomTrailing
            }
        }

        private var backgroundColor: Color {
            switch type {
            case .left:
                .textPrimary
            case .right:
                .greyScaleWhite
            }
        }

        private var image: ImageResource {
            switch type {
            case .left:
                .chatBalloonLeft
            case .right:
                .chatBalloonRight
            }
        }

        private var horizontalOffset: CGFloat {
            switch type {
            case .left:
                -3
            case .right:
                3
            }
        }
    }
}

#Preview {
    VStack {
        ChatMessagesView.ChatContainer(datetime: KInstant.companion.DISTANT_FUTURE, type: .left) {
            Text("Left Container")
        }

        ChatMessagesView.ChatContainer(datetime: KInstant.companion.DISTANT_FUTURE, type: .right) {
            Text("Right Container")
        }
    }
    .preferredColorScheme(.dark)
}
