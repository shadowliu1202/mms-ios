import Foundation
import SwiftUI

extension View {
    func mmsDialog(
        isPresented: Bool,
        title: LocalizedStringKey,
        content: LocalizedStringKey,
        confirmAction: MmsDialog.Action
    ) -> some View {
        overlay {
            if isPresented {
                MmsDialog(
                    title: title,
                    content: content,
                    confirmAction: confirmAction
                )
            }
        }
    }

    func mmsDialog(
        isPresented: Bool,
        title: LocalizedStringKey,
        content: LocalizedStringKey,
        leftAction: MmsDialog.Action?,
        rightAction: MmsDialog.Action
    ) -> some View {
        overlay {
            if isPresented {
                MmsDialog(
                    title: title,
                    content: content,
                    leftAction: leftAction,
                    rightAction: rightAction
                )
            }
        }
    }
}

struct MmsDialogBackground<C: View>: View {
    let content: () -> C

    var body: some View {
        ZStack {
            Color.greyScaleBlack.opacity(0.8)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea(.all)
        }.overlay(content: {
            VStack(spacing: 0) {
                content()
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 6).foregroundStyle(.greyScaleWhite))
            .padding(16)
        })
    }
}

struct MmsDialog: View {
    struct Action {
        let text: LocalizedStringKey
        let onTrigger: () -> Void
    }

    let title: LocalizedStringKey
    let content: LocalizedStringKey
    let leftAction: Action?
    let rightAction: Action

    init(title: LocalizedStringKey, content: LocalizedStringKey, leftAction: Action?, rightAction: Action) {
        self.title = title
        self.content = content
        self.leftAction = leftAction
        self.rightAction = rightAction
    }

    init(title: LocalizedStringKey, content: LocalizedStringKey, confirmAction: Action) {
        self.title = title
        self.content = content
        leftAction = nil
        rightAction = confirmAction
    }

    var body: some View {
        MmsDialogBackground {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.greyScaleBlack)
                Spacer().frame(height: 16)
                Text(content)
                    .font(.system(size: 16))
                    .foregroundStyle(.textSecondary)
                Spacer().frame(height: 32)
                
                HStack(spacing: 16) {
                    Spacer()
                    if let leftAction {
                        Button { leftAction.onTrigger() } label: {
                            Text(leftAction.text)
                                .font(.system(size: 14, weight: .bold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .foregroundStyle(.primaryForLight)
                        }
                    }
                    Button { rightAction.onTrigger() } label: {
                        Text(rightAction.text)
                            .font(.system(size: 14, weight: .bold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .foregroundStyle(.primaryForLight)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    ZStack {}
        .mmsDialog(
            isPresented: true,
            title: "title",
            content: "content",
            leftAction: .init(text: "Cancel", onTrigger: {}),
            rightAction: .init(text: "Confirm", onTrigger: {})
        )
}
