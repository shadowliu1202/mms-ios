import SwiftUI

struct ExpandableView<Content, Title>: View where Content: View, Title: View {
    enum Identifier: String {
        case blockHeader
        case blockContent
    }

    @State private var isExpand = false

    let bottomLineVisible: Bool
    let contentAlignment: HorizontalAlignment
    var item: Title
    @ViewBuilder var contentView: () -> Content
    init(
        @ViewBuilder item: () -> Title,
        bottomLineVisible: Bool = false,
        contentAlignment: HorizontalAlignment = .center,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.bottomLineVisible = bottomLineVisible
        self.contentAlignment = contentAlignment
        self.item = item()
        contentView = content
    }

    var body: some View {
        VStack(alignment: contentAlignment, spacing: 0) {
            VStack(spacing: 0) {
                Separator()
                HStack {
                    item
                    Spacer()
                    Image(isExpand ? "arrow-drop-up" : "arrow-drop-down")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                    Spacer().width(24)
                }
                if isExpand || bottomLineVisible {
                    Separator()
                }
            }
            .contentShape(Rectangle())
            .id(Identifier.blockHeader.rawValue)
            .onTapGesture {
                withAnimation {
                    isExpand.toggle()
                }
            }
            if isExpand {
                contentView().id(Identifier.blockContent.rawValue)
            }
        }
    }
}

#Preview {
    ExpandableView(item: {
        VStack {
            Text("Hello World!")
        }
        .padding()
    }, bottomLineVisible: true) {
        VStack {
            Text("Hello World!")
        }
        .padding()
    }
}
