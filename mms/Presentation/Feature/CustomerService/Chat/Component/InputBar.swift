import Foundation
import PhotosUI
import SwiftUI

extension ChatRoomView {
    struct InputBar: View {
        @Environment(\.isEnabled) var isEnable
        @State private var selectedItem: [PhotosPickerItem] = []
        @State private var inputText: String = ""

        let onSendImage: ([PhotosPickerItem]) -> Void
        let onSendText: (String) -> Void
        let onTextChange: (String) -> Void

        var body: some View {
            HStack(alignment: .bottom, spacing: 8) {
                PermissionAwarePhotosPicker(selection: $selectedItem, maxSelectionCount: 3) {
                    Image(.camera)
                        .renderingMode(.template)
                        .colorMultiply(isEnable ? .greyScaleBlack : .textPrimary)
                }
                .buttonStyle(NoneTransparentStyle())

                TextField(text: $inputText, axis: .vertical) {
                    if !isEnable {
                        Text("customerservice_chat_ended")
                            .font(.system(size: 16))
                            .foregroundStyle(.textPrimary)
                    }
                }
                .textFieldStyle(BorderStyle())
                .foregroundStyle(.black)
                .multilineTextAlignment(.leading)

                Button {
                    onSendText(inputText)
                    inputText = ""
                } label: {
                    Image(isEnable && !inputText.isEmpty ? .sendMessageActive : .sendMessageInactive)
                }
                .disabled(inputText.isEmpty)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.white)
            .onChange(of: selectedItem) {
                onSendImage(selectedItem)
                selectedItem = []
            }
            .onChange(of: inputText) { onTextChange(inputText) }
        }
    }

    private struct BorderStyle: TextFieldStyle {
        @Environment(\.isEnabled) var isEnabled

        func _body(configuration: TextField<Self._Label>) -> some View {
            configuration.body
                .foregroundStyle(isEnabled ? .greyScaleDefault : .textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(lineWidth: 1)
                        .foregroundStyle(.greyScaleBlack.opacity(0.3))
                )
        }
    }

    private struct NoneTransparentStyle: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
        }
    }
}

#Preview {
    ChatRoomView.InputBar(
        onSendImage: { _ in },
        onSendText: { _ in },
        onTextChange: { _ in }
    )
    .preferredColorScheme(.dark)
}
