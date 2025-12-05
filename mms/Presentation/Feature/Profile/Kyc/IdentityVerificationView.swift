import PhotosUI
import shared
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
    @State private var isFileNotSupportedShow: Bool = false

    var body: some View {
        IdentityVerificationContent(
            frontIdentityState: model.uploadStates[.frontIdentity]!,
            backIdentityState: model.uploadStates[.backIdentity]!,
            selfieState: model.uploadStates[.selfie]!,
            onUploadImage: { model.uploadImage(type: $0, image: $1) },
            onRemoveImage: { model.remove(type: $0) },
            onFileSizeExceeded: {
                showToast(
                    .init(
                        image: .image,
                        content: "kyc_msg_image_over_size",
                        type: .error,
                        position: .center
                    )
                )
            },
            onFileNotSupported: {
                isFileNotSupportedShow = true
            },
            onSubmit: { front, back, selfie in model.submit(frontIdentity: front, backIdentity: back, selfie: selfie) },
            onDismiss: { dismiss() }
        )
        .onConsume(model, handleError) { event in
            switch event {
            case .success:
                dismiss()
            case .fileNotSupported:
                isFileNotSupportedShow = true
            case .fileUploaded:
                showToast(
                    .init(
                        image: .image,
                        content: "kyc_form_image_upload_successful",
                        type: .general,
                        position: .center
                    )
                )
            }
        }
        .alert("common_kindly_remind", isPresented: $isFileNotSupportedShow) {
            Button("common_ok") {}
        } message: {
            Text("kyc_msg_image_incorrect_format")
        }
    }
}

private struct IdentityVerificationContent: View {
    private static let QualifiedIdListURL: String = "app://QualifiedIdListURL"
    @State private var showQualifiedIdList: Bool = false

    let frontIdentityState: IdentityVerificationModel.UploadState
    let backIdentityState: IdentityVerificationModel.UploadState
    let selfieState: IdentityVerificationModel.UploadState

    let onUploadImage: (IdentityVerificationModel.UploadType, Data) -> Void
    let onRemoveImage: (IdentityVerificationModel.UploadType) -> Void
    let onFileSizeExceeded: () -> Void
    let onFileNotSupported: () -> Void
    let onSubmit: (UploadedImage, UploadedImage?, UploadedImage) -> Void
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
                    state: frontIdentityState,
                    onUploadImage: { onUploadImage(.frontIdentity, $0) },
                    onRemoveImage: { onRemoveImage(.frontIdentity) },
                    onFileSizeExceeded: { onFileSizeExceeded() },
                    onFileNotSupported: onFileNotSupported
                )
                Spacer().height(32)
                ImageBlock(
                    title: "kyc_form_identity_verification_2nd_id_front_side",
                    description: nil,
                    state: backIdentityState,
                    onUploadImage: { onUploadImage(.backIdentity, $0) },
                    onRemoveImage: { onRemoveImage(.backIdentity) },
                    onFileSizeExceeded: { onFileSizeExceeded() },
                    onFileNotSupported: onFileNotSupported
                )
                Spacer().height(32)
                ImageBlock(
                    title: "kyc_form_selfie_with_id",
                    description: "kyc_form_selfie_with_id_content",
                    state: selfieState,
                    onUploadImage: { onUploadImage(.selfie, $0) },
                    onRemoveImage: { onRemoveImage(.selfie) },
                    onFileSizeExceeded: { onFileSizeExceeded() },
                    onFileNotSupported: onFileNotSupported
                )
                Spacer().height(32)
                Button {
                    onSubmit(frontIdentityState.uploadedImage!, backIdentityState.uploadedImage, selfieState.uploadedImage!)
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
        if case (.uploaded, .uploaded) = (frontIdentityState, selfieState) {
            true
        } else {
            false
        }
    }
}

private extension IdentityVerificationModel.UploadState {
    var uploadedImage: UploadedImage? {
        if case let .uploaded(_, image) = self { return image }
        return nil
    }
}

private struct ImageBlock: View {
    private static let MaxFileSize: Int64 = 20 * 1024 * 1024

    @State var photoPickerItem: PhotosPickerItem?

    let title: LocalizedStringKey
    let description: LocalizedStringKey?
    let state: IdentityVerificationModel.UploadState
    let onUploadImage: (Data) -> Void
    let onRemoveImage: () -> Void
    let onFileSizeExceeded: () -> Void
    let onFileNotSupported: () -> Void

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

            let (isUploading, data): (Bool, Data?) = switch state {
            case let .uploading(data):
                (true, data)
            case let .uploaded(data, _):
                (false, data)
            case .pending:
                (false, nil)
            }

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
                        Group {
                            if isUploading {
                                ProgressView()
                            } else {
                                Image(.delete)
                                    .renderingMode(.template)
                                    .foregroundStyle(.themeColor(for: .onPrimary))
                            }
                        }
                        .padding(8)
                        .background(.themeColor(for: .textPrimary).opacity(0.9))
                        .cornerRadius(8)
                        .onTapGesture { if !isUploading { onRemoveImage() } }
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
                if let photoPickerItem {
                    if let data = try? await photoPickerItem.loadTransferable(type: Data.self) {
                        if data.count > ImageBlock.MaxFileSize {
                            onFileSizeExceeded()
                        } else {
                            onUploadImage(data)
                        }
                    } else {
                        onFileNotSupported()
                    }
                    self.photoPickerItem = nil
                }
            }
        }
    }
}

#Preview {
    IdentityVerificationContent(
        frontIdentityState: .pending,
        backIdentityState: .pending,
        selfieState: .pending,
        onUploadImage: { _, _ in },
        onRemoveImage: { _ in },
        onFileSizeExceeded: {},
        onFileNotSupported: {},
        onSubmit: { _, _, _ in },
        onDismiss: {}
    )
    .environment(\.theme, .default)
}
