import SwiftUI

private struct OverlayLoadingCover: View {
    var body: some View {
        ZStack {
            ProgressView()
            Color.greyScaleDefault.opacity(0.8).ignoresSafeArea()
        }
    }
}

extension View {
    func overlayLoadingCover(isVisible: Bool) -> some View {
        overlay {
            if isVisible {
                OverlayLoadingCover()
            }
        }
    }
}

#Preview {
    OverlayLoadingCover()
}
