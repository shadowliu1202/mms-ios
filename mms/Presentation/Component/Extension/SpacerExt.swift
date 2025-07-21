import SwiftUI

extension Spacer {
    func fixed(_ size: CGFloat) -> some View {
        frame(height: size).fixedSize()
    }

    func width(_ fixSize: CGFloat) -> some View {
        frame(width: fixSize).fixedSize()
    }

    func height(_ fixSize: CGFloat) -> some View {
        frame(height: fixSize).fixedSize()
    }
}
