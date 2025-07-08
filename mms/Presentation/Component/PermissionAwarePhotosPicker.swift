import SwiftUI
import PhotosUI

struct PermissionAwarePhotosPicker<Label: View>: View {
    @Binding var selection: [PhotosPickerItem]
    let maxSelectionCount: Int
    let label: () -> Label

    @State private var authStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)

    var body: some View {
        Group {
            if authStatus == .authorized || authStatus == .limited {
                PhotosPicker(
                    selection: $selection,
                    maxSelectionCount: maxSelectionCount,
                    matching: .images,
                    photoLibrary: .shared(),
                    label: label
                )

            } else {
                Button(action: handlePhotoPermission, label: label)
            }
        }
    }

    private func handlePhotoPermission() {
        switch authStatus {
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { authStatus = $0 }
        case .restricted, .denied:
            if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
        default:
            break
        }
    }
}
