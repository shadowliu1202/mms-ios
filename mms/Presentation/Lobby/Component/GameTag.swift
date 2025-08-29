import shared
import SwiftUI
import WrappingHStack

enum TagItem: Hashable {
    case all
    case recommend
    case new
    case custom(GameTag.Custom)
}

struct TagsView: View {
    let tags: [TagItem]
    @State var selectTags: Set<TagItem>
    var onUpdateSelectTags: ([TagItem]) -> Void = { _ in }

    var body: some View {
        WrappingHStack(alignment: .leading) {
            ForEach(tags, id: \.self) { tag in
                switch tag {
                case .all:
                    TagView(name: "common_all", isSelected: selectTags.contains(tag)) {
                        selectTags = [tag]
                        onUpdateSelectTags(Array(selectTags))
                    }
                case .new:
                    TagView(name: "common_new", isSelected: selectTags.contains(tag)) {
                        selectTags = [tag]
                        onUpdateSelectTags(Array(selectTags))
                    }
                case .recommend:
                    TagView(name: "common_recommand", isSelected: selectTags.contains(tag)) {
                        selectTags = [tag]
                        onUpdateSelectTags(Array(selectTags))
                    }
                case let .custom(customTag):
                    TagView(name: "\(customTag.name)", isSelected: selectTags.contains(tag)) {
                        if selectTags.contains(tag) {
                            selectTags.remove(tag)
                            if selectTags.isEmpty {
                                selectTags.insert(.all)
                            }
                        } else {
                            selectTags.remove(.all)
                            selectTags.remove(.new)
                            selectTags.remove(.recommend)
                            selectTags.insert(tag)
                        }
                        onUpdateSelectTags(Array(selectTags))
                    }
                }
            }
        }
    }
}

struct TagView: View {
    let name: LocalizedStringKey
    let isSelected: Bool
    let onSelected: () -> Void

    var body: some View {
        Button {
            onSelected()
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Text(name)
                    .font(
                        Font.custom("PingFang SC", size: 12)
                            .weight(.medium)
                    )
                    .multilineTextAlignment(.center)
                    .foregroundColor(isSelected ? .white : .textPrimary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(tagBackground())
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.5), radius: 9, x: 4, y: 4)
        }
    }

    @ViewBuilder
    func tagBackground() -> some View {
        if isSelected {
            LinearGradient(
                stops: [
                    Gradient.Stop(color: .gradientTagFocus, location: 0.00),
                    Gradient.Stop(color: .primaryDefault, location: 1.00),
                ],
                startPoint: UnitPoint(x: -0.23, y: 0.36),
                endPoint: UnitPoint(x: 0.5, y: 1.64)
            )
        } else {
            LinearGradient(
                stops: [
                    Gradient.Stop(color: .gradientTag, location: 0.00),
                    Gradient.Stop(color: .gradientTagEnd, location: 1.00),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
        }
    }
}

#Preview {
    @Previewable @State var tags: [TagItem] = [.all, .new, .custom(.init(id: 10, name: "Test", count: 3)), .custom(.init(id: 2, name: "Test1", count: 2))]
    @Previewable @State var selectTags: Set<TagItem> = [.all]
    TagsView(tags: tags, selectTags: selectTags)
}

extension Set where Element == TagItem {
    func mapToCustomTags() -> [GameTag.Custom] {
        compactMap { item in
            if case let .custom(customTag) = item {
                return customTag
            }
            return nil
        }
    }
}
