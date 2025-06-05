import CoreGraphics
import SwiftUI

/// - Default color = greyScaleDivider
/// - Default lineWidth = 1
struct Separator: View {
    var color: Color = .greyScaleDivider
    var lineWidth: CGFloat = 1

    var body: some View {
        Rectangle()
            .foregroundColor(color)
            .frame(height: lineWidth)
    }
}

struct Separator_Previews: PreviewProvider {
    static var previews: some View {
        Separator()
            .previewLayout(.sizeThatFits)
    }
}
