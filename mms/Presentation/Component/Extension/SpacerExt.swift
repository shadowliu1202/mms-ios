import SwiftUI

extension Spacer {
    func fixed(_ size: CGFloat) -> some View {
        frame(height: size).fixedSize()
    }
}
