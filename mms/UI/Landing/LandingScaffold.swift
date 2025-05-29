import Foundation
import SwiftUI

struct LandingViewScaffold<Content: View, NavContent: NavItem>: View {
    private let content: Content
    let navItem: NavContent
    let items: [ItemViews]
    let scrollable: Bool
    let topPadding: CGFloat?
    let bottomPadding: CGFloat?

    init(
        navItem: NavContent = .back(),
        items: [ItemViews] = [],
        scrollable: Bool = true,
        topPadding: CGFloat = 30,
        bottomPadding: CGFloat = 96,
        @ViewBuilder content: () -> Content
    ) {
        self.navItem = navItem
        self.items = items
        self.scrollable = scrollable
        self.topPadding = topPadding
        self.bottomPadding = bottomPadding
        self.content = content()
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if scrollable {
                ScrollView {
                    wrappedContent()
                }
            } else {
                wrappedContent()
            }
        }
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        .background(.themeColor(for:.background) , ignoresSafeAreaEdges: .all)
        .safeAreaInset(edge: .top, spacing: 0) {
            LandingNavigationBar(navItem: navItem, items: items)
                .background(.themeColor(for: .barBackground))
        }
        .navigationBarHidden(true)
    }

    @ViewBuilder
    private func wrappedContent() -> some View {
        VStack(spacing: 0) {
            Spacer().frame(height: topPadding)
            content
            Spacer().frame(height: bottomPadding)
        }
    }
}

enum ItemViews {
    case custom(NavigationItem<AnyView>)
    case cs(CsItem)
}

struct LandingNavigationBar: View {
    let navItem: any NavItem
    let items: [ItemViews]
    @Environment(\.dismiss) var dismiss
    @Environment(\.isCsProcessing) var inCs: Binding<Bool>
    init(navItem: any NavItem, items: [ItemViews]) {
        self.navItem = navItem
        self.items = items
    }

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            if !navItem.isEmpty {
                HStack(spacing: 0) {
                    AnyView(navItem)
                    Spacer()
                }
            }

            Image(.navigationIcon)
                .frame(height: 16)

            HStack(alignment: .center, spacing: 0) {
                Spacer()
                ForEach(0 ..< items.count, id: \.self) { index in
                    switch items[index] {
                    case let .cs(view):
                        if !inCs.wrappedValue {
                            view
                            if index < items.count - 1 { divider() }
                        } else {
                            EmptyView()
                        }
                    case let .custom(view):
                        view
                        if index < items.count - 1 { divider() }
                    }
                }
            }
        }
        .frame(height: 56)
        .padding(.horizontal, 30)
    }

    @ViewBuilder
    private func divider() -> some View {
        Text("|")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.textSecondary)
            .padding(.horizontal, 8)
    }
}

#Preview {
    LandingNavigationBar(navItem: EmptyItem(), items: [])
}

struct NavigationItem<Content: View>: View {
    private let content: Content
    init(_ key: LocalizedStringKey, action: @escaping () -> Void) {
        let button = Button(
            action: action,
            label: {
                Text(key)
                    .fontWeight(.semibold)
                    .foregroundStyle(.greyScaleIcon)
            }
        )
        content = AnyView(button) as! Content
    }

    init(@ViewBuilder _ content: @escaping () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
    }
}

struct CsItem: View {
//    @Environment(\.startCS) private var startCS
    var body: some View {
        Button(
            action: {
//                startCS()
            },
            label: {
                Text("customerservice_action_bar_title")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.greyScaleIcon)
            }
        )
    }
}

extension ItemViews {
    static func cs() -> ItemViews {
        .cs(CsItem())
    }
}

protocol NavItem: View {
    associatedtype Label: View
    var action: () -> Void { get }
    func label() -> Label
    var isEmpty: Bool { get }
}

extension NavItem {
    var body: some View {
        Button(
            action: action,
            label: label
        )
        .buttonStyle(.plain)
    }

    var isEmpty: Bool { false }
}

struct BackItem: NavItem {
    @Environment(\.dismiss) var dismiss
    var action: () -> Void {
        { dismiss() }
    }

    func label() -> some View {
        Image(.arrowLeft).frame(width: 24, height: 24)
    }
}

extension NavItem where Self == BackItem {
    static func back() -> BackItem {
        BackItem()
    }
}

struct CloseItem: NavItem {
    var action: () -> Void
    func label() -> some View {
        Image(.close).frame(width: 24, height: 24)
    }
}

extension NavItem where Self == CloseItem {
    static func close(action: @escaping () -> Void) -> CloseItem {
        CloseItem(action: action)
    }
}

struct EmptyItem: NavItem {
    var action: () -> Void = {}
    var isEmpty: Bool { true }
    func label() -> some View {
        EmptyView()
    }
}

extension NavItem where Self == EmptyItem {
    static func empty() -> EmptyItem {
        EmptyItem()
    }
}
