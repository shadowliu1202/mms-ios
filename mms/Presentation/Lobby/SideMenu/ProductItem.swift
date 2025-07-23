import shared
import SwiftUI

extension DrawerContent {
    struct ProductItem: View {
        @State var isSelect: Bool
        let maintainStatus: MaintananceStatus
        let title: LocalizedStringKey
        let image: ImageResource
        let onClick: () -> Void

        var body: some View {
            Button {
                onClick()
            } label: {
                Label(title: {
                    Text(title)
                }, icon: {
                    ZStack(alignment: .center) {
                        Circle()
                            .fill(isSelect ? .primaryDefault.opacity(0.5) : .greyScaleDefault)
                        Image(image)
                            .resizable()
                            .renderingMode(isSelect ? .template : .original)
                            .foregroundColor(.white)
                            .padding(10)
                            .overlay {
                                if case let .until(time) = maintainStatus {
                                    Circle()
                                        .fill(.greyScaleDefault.opacity(0.7))
                                        .stroke(Color.gray, style: StrokeStyle(lineWidth: 2, dash: [2, 2]))
                                    let remain = time.toDate().timeIntervalSince(Date())
                                    Text(formatTimeInterval(remain))
                                        .multilineTextAlignment(.center)
                                        .foregroundColor(.white)
                                        .font(Font.custom("PingFang SC", size: 12).weight(.semibold))
                                }
                            }
                    }
                    .frame(width: 56, height: 56)
                })
                .labelStyle(VerticalLabelStyle(isSelect: isSelect))
            }
        }
    }
}

private struct VerticalLabelStyle: LabelStyle {
    let isSelect: Bool
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.icon
            configuration.title
                .font(Font.custom("PingFang SC", size: 14))
                .multilineTextAlignment(.center)
                .foregroundColor(isSelect ? .greyScaleWhite : .textPrimary)
        }
    }
}

private func formatTimeInterval(_ interval: TimeInterval) -> String {
    let formatter = DateComponentsFormatter()
    formatter.allowedUnits = [.minute, .second]
    formatter.unitsStyle = .positional // Outputs "mm:ss"
    formatter.zeroFormattingBehavior = .pad // Ensures leading zeros (e.g., "05:09")
    return formatter.string(from: interval) ?? "00:00"
}
