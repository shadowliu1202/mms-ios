import PhotosUI
import SwiftUI

extension View {
    func identityVerificationDestination() -> some View {
        navigationDestination(for: IdentityVerificationView.Destination.self) { _ in
            IdentityVerificationView()
        }
    }
}

struct IdentityVerificationView: View {
    struct Destination: Hashable {}
    @Environment(\.dismiss) var dismiss
    @Environment(\.showToast) var showToast
    @Environment(\.handleError) var handleError
    @State private var model = IdentityVerificationModel()

    var body: some View {
        IdentityVerificationContent(
            onFileSizeExceeded: { showToast(.init(text: "kyc_msg_image_over_size")) },
            onSubmit: { front, back, selfie in model.submit(frontIdentity: front, backIdentity: back, selfie: selfie) },
            onDismiss: { dismiss() }
        )
        .onConsume(model, handleError){event in
            dismiss()
        }
    }
}

private struct IdentityVerificationContent: View {
    private static let QualifiedIdListURL: String = "app://QualifiedIdListURL"
    @State private var showQualifiedIdList: Bool = false

    @State private var frontIdentityItem: PhotosPickerItem?
    @State private var backIdentityItem: PhotosPickerItem?
    @State private var selfieItem: PhotosPickerItem?
    @State private var frontIdentityData: Data?
    @State private var backIdentityData: Data?
    @State private var selfieData: Data?

    let onFileSizeExceeded: () -> Void
    let onSubmit: (Data, Data?, Data) -> Void
    let onDismiss: () -> Void

    var body: some View {
        Scaffold {
            VStack(spacing: 0) {
                Image(.kyc)

                Spacer().height(12)

                Text("kyc_form_identity_verification")
                    .themeFont(.title)
                    .bold()

                Spacer().height(32)

                Text(clickableString())
                    .multilineTextAlignment(.center)
                    .themeFont(.subheadline)
                    .environment(\.openURL, OpenURLAction { url in
                        switch url.absoluteString {
                        case IdentityVerificationContent.QualifiedIdListURL:
                            showQualifiedIdList = true
                            return .handled
                        default:
                            return .systemAction
                        }
                    })

                Spacer().height(32)
                ImageBlock(
                    title: "kyc_form_identity_verification_1st_id_front_side",
                    description: nil,
                    photoPickerItem: $frontIdentityItem,
                    data: $frontIdentityData,
                    onFileSizeExceeded: {onFileSizeExceeded()}
                )
                Spacer().height(32)
                ImageBlock(
                    title: "kyc_form_identity_verification_2nd_id_front_side",
                    description: nil,
                    photoPickerItem: $backIdentityItem,
                    data: $backIdentityData,
                    onFileSizeExceeded: {onFileSizeExceeded()}
                )
                Spacer().height(32)
                ImageBlock(
                    title: "kyc_form_selfie_with_id",
                    description: "kyc_form_selfie_with_id_content",
                    photoPickerItem: $selfieItem,
                    data: $selfieData,
                    onFileSizeExceeded: {onFileSizeExceeded()}
                )
                Spacer().height(32)
                Button {
                    onSubmit(frontIdentityData!, backIdentityData, selfieData!)
                }
                label: {
                    Text("common_submit")
                        .themeFont(.title3)
                        .bold()
                        .padding(12)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.gradient())
                .disabled(!isSubmitEnable)

                Spacer().height(32)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .padding(.horizontal, 32)
        }
        .topBar(
            leadingView: { NavigationButton(imageResource: .close) { onDismiss() } },
            trailingView: { MenuBalanceView() }
        )
        .adaptiveSheet(isPresented: $showQualifiedIdList) {
            ZStack(alignment: .top) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Image(.help)

                        Spacer().height(16)

                        Text("kyc_form_qualified_id_list")
                            .themeFont(.title2)
                            .bold()

                        Spacer().height(8)
                        Text("kyc_form_qualified_id_list_content")
                            .themeFont(.body)
                            .lineSpacing(8)
                            .opacity(0.75)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(32)
                }
                HStack(spacing: 0) {
                    Spacer()
                    NavigationButton(imageResource: .close) { showQualifiedIdList = false }
                }
                .padding(12)
            }
            .interactiveDismissDisabled()
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(24)
        }
    }

    private func clickableString() -> AttributedString {
        var attributed = AttributedString(localized: "kyc_form_identity_verification_content")

        if let range = attributed.range(of: String(localized: "kyc_form_identity_verification_highlight")) {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = .body
            attributed[range].link = URL(string: IdentityVerificationContent.QualifiedIdListURL)!
        }

        return attributed
    }

    private var isSubmitEnable: Bool {
        frontIdentityItem != nil && selfieItem != nil
    }
}

private struct ImageBlock: View {
    private static let MaxFileSize: Int64 = 20 * 1024 * 1024

    let title: LocalizedStringKey
    let description: LocalizedStringKey?
    @Binding var photoPickerItem: PhotosPickerItem?
    @Binding var data: Data?
    let onFileSizeExceeded: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .themeFont(.title3)
                .bold()

            if let description {
                Spacer().height(8)
                Text(description)
                    .themeFont(.body)
                    .bold()
            }

            Spacer().height(16)

            if let data {
                Image(uiImage: UIImage(data: data)!)
                    .resizable()
                    .aspectRatio(8 / 5, contentMode: .fit)
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .inset(by: 0.5)
                            .stroke(.black.opacity(0.1), lineWidth: 1)
                    )
                    .overlay(alignment: .topLeading) {
                        Image(.delete)
                            .renderingMode(.template)
                            .foregroundStyle(.themeColor(for: .onPrimary))
                            .padding(8)
                            .background(.themeColor(for: .textPrimary).opacity(0.9))
                            .cornerRadius(8)
                            .onTapGesture { photoPickerItem = nil }
                            .padding(12)
                    }
            } else {
                PhotosPicker(selection: $photoPickerItem, matching: .images) {
                    Text("kyc_btn_add_image")
                        .themeFont(.title3)
                        .bold()
                        .padding(12)
                        .foregroundStyle(.themeColor(for: .textPrimary))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderShadow())
            }
        }
        .onChange(of: photoPickerItem) {
            Task {
                if let data = try? await photoPickerItem?.loadTransferable(type: Data.self) {
                    if data.count > ImageBlock.MaxFileSize {
                        photoPickerItem = nil
                        self.data = nil
                        onFileSizeExceeded()
                    } else {
                        self.data = data
                    }
                } else {
                    data = nil
                }
            }
        }
    }
}

#Preview {
    IdentityVerificationContent(
        onFileSizeExceeded: {},
        onSubmit: { _, _, _ in },
        onDismiss: {}
    )
    .environment(\.theme, .default)
}
