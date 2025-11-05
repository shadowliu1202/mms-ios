import SwiftUI
import Theming

struct TermsView: View {
    let terms: [Term]

    var body: some View {
        VStack(alignment: .leading) {
            ForEach(Array(terms.enumerated()), id: \.offset) { _, term in
                termView(term)
            }
        }
    }

    @ViewBuilder
    private func termView(_ term: Term, hasSpace: Bool = true) -> some View {
        switch term {
        case let .title(text):
            AnyView(TitleView(title: text, hasSpace: hasSpace))

        case let .subTitle(text):
            AnyView(SubTitleView(subTitle: text, hasSpace: hasSpace))

        case let .textData(content):
            AnyView(TextTermView(content: content, hasSpace: hasSpace))

        case let .listData(type, content):
            AnyView(ListTermView(type: type, content: content, hasSpace: hasSpace))

        case let .tab(content):
            AnyView(
                HStack(alignment: .top) {
                    Text("\t")
                    VStack(alignment: .leading) {
                        ForEach(Array(content.enumerated()), id: \.offset) { _, subTerm in
                            termView(subTerm, hasSpace: false)
                        }
                    }
                }
            )
        }
    }
}

private struct TitleView: View {
    let title: LocalizedStringKey
    var hasSpace: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if hasSpace { Spacer().frame(height: 32) }
            Text(title)
                .themeFont(.callout)
                .bold()
                .foregroundStyle(.themeColor(for: .textPrimary))
        }
    }
}

private struct SubTitleView: View {
    let subTitle: LocalizedStringKey
    var hasSpace: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if hasSpace { Spacer().frame(height: 16) }
            Text(subTitle)
                .themeFont(.callout)
                .fontWeight(.semibold)
                .foregroundStyle(.themeColor(for: .textPrimary))
        }
    }
}

private struct TextTermView: View {
    let content: LocalizedStringKey
    var hasSpace: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if hasSpace { Spacer().frame(height: 16) }
            Text(content)
                .themeFont(.callout)
                .foregroundStyle(.themeColor(for: .textPrimary))
        }
    }
}

private struct ListTermView: View {
    let type: Term.ListType
    let content: [LocalizedStringKey]
    var hasSpace: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if hasSpace { Spacer().frame(height: 16) }

            ForEach(Array(content.enumerated()), id: \.offset) { index, text in
                HStack(alignment: .top) {
                    Text(marker(for: index) + "\t")
                    Text(text)
                }
            }
        }
        .themeFont(.callout)
        .foregroundStyle(.themeColor(for: .textPrimary))
    }

    private func marker(for index: Int) -> String {
        switch type {
        case .bullet: "•"
        case .number: "\(index + 1)."
        }
    }
}
