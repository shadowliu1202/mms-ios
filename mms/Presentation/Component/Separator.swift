import CoreGraphics
import SwiftUI

/// - Default color = greyScaleDivider
/// - Default lineWidth = 1
struct Separator: View {
    var color: UIColor = .greyScaleDivider
    var lineWidth: CGFloat = 1

    var body: some View {
        Rectangle()
            .foregroundColor(.init(color))
            .frame(height: lineWidth)
    }
}

#Preview {
    Separator()
}
