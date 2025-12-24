import SwiftUI

struct BreadcrumbBackButton: View {
    let image: ImageResource
    let key: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button { action() } label: {
            HStack(spacing: 0) {
                Image(image)
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: 16, height: 16)
                    .foregroundStyle(.themeColor(for: .primary))
                Text(key)
                    .themeFont(.body)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))
                    .padding(6)
            }
            .padding(.leading, 16)
        }
        .buttonStyle(Style())
    }

    private struct Style: ButtonStyle {
        @Environment(\.isEnabled) var isEnabled: Bool

        func makeBody(configuration: Self.Configuration) -> some View {
            configuration.label
                .background(
                    ButtonShape()
                        .stroke(.themeColor(for: .border), lineWidth: 1)
                )
                .opacity(configuration.isPressed ? 0.8 : 1.0)
        }
    }

    private struct ButtonShape: Shape {
        var arrowWidth: CGFloat = 16
        var cornerRadius: CGFloat = 8
        var curveOffset: CGFloat = 3

        func path(in rect: CGRect) -> Path {
            var path = Path()

            let leftEdge = rect.minX + arrowWidth
            let rightEdge = rect.maxX
            let topEdge = rect.minY
            let bottomEdge = rect.maxY
            let midY = rect.midY

            // 左上 -> 右上
            path.move(to: CGPoint(x: leftEdge + cornerRadius, y: topEdge))
            path.addLine(to: CGPoint(x: rightEdge - cornerRadius, y: topEdge))

            // 右上圓角
            path.addArc(tangent1End: CGPoint(x: rightEdge, y: topEdge),
                        tangent2End: CGPoint(x: rightEdge, y: topEdge + cornerRadius),
                        radius: cornerRadius)
            // 右上 -> 右下
            path.addLine(to: CGPoint(x: rightEdge, y: bottomEdge - cornerRadius))

            // 右下圓角
            path.addArc(tangent1End: CGPoint(x: rightEdge, y: bottomEdge),
                        tangent2End: CGPoint(x: rightEdge - cornerRadius, y: bottomEdge),
                        radius: cornerRadius)

            // 右下 -> 左下
            path.addLine(to: CGPoint(x: leftEdge + curveOffset, y: bottomEdge))

            // 左下圓角 -> 箭頭中心
            path.addQuadCurve(
                to: CGPoint(
                    x: rect.minX,
                    y: midY
                ),
                control: CGPoint(x: leftEdge, y: bottomEdge)
            )

            // 箭頭中心 -> 左上圓角
            path.addQuadCurve(
                to: CGPoint(x: leftEdge + curveOffset, y: topEdge),
                control: CGPoint(x: leftEdge, y: topEdge)
            )

            path.closeSubpath()
            return path
        }
    }
}
