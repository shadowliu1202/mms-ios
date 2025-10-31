import SwiftUI

private struct MmsPopover<Content: View>: View {
    @State private var textHeight: CGFloat = 0

    let content: () -> Content
    var body: some View {
        content()
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .fixedSize(horizontal: false, vertical: true)
            .overlay {
                Color.clear
                    .onGeometryChange(for: CGSize.self) { proxy in
                        proxy.size
                    } action: { newValue in
                        textHeight = newValue.height
                    }
            }
            .frame(height: textHeight)
            .presentationCompactAdaptation(.popover)
    }
}

extension View {
    func mmsPopover(
        isPresented: Binding<Bool>,
        attachmentAnchor: PopoverAttachmentAnchor = .rect(.bounds),
        arrowEdge: Edge? = nil,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        popover(isPresented: isPresented, attachmentAnchor: attachmentAnchor, arrowEdge: arrowEdge) {
            MmsPopover { content() }
        }
    }

    func mmsPopover<Item>(
        item: Binding<Item?>,
        attachmentAnchor: PopoverAttachmentAnchor = .rect(.bounds),
        arrowEdge: Edge? = nil,
        @ViewBuilder content: @escaping (Item) -> some View
    ) -> some View where Item: Identifiable {
        popover(item: item, attachmentAnchor: attachmentAnchor, arrowEdge: arrowEdge) { i in
            MmsPopover { content(i) }
        }
    }
}

#Preview {
    Text("Preview")
        .mmsPopover(isPresented: .constant(true)) {
            Text(String(repeating: "Hello, World!", count: 20))
        }
}
