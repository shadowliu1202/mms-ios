import SwiftUI

extension ToastManager {
    struct TopToastView: View {
        let config: ToastConfig
        var safeArea: UIEdgeInsets
        let onRemoveView: () -> Void

        @State private var animateToast: Bool = false
        @State private var viewHeight: CGFloat = 0

        var body: some View {
            let backgroundColor: Color = switch config.type {
            case .info:
                .statusInfo
            case .error:
                .statusFailed
            case .warning:
                .statusWarning
            case .success:
                .statusSuccess
            case .general:
                .statusGeneral
            }
            let foregroundColor: Color = switch config.type {
            case .info:
                .onStatusInfo
            case .error:
                .onStatusFailed
            case .warning:
                .onStatusWarning
            case .success:
                .onStatusSuccess
            case .general:
                .onStatusGeneral
            }
            HStack(alignment: .top, spacing: 8) {
                Image(config.image)
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: 24, height: 24)
                VStack(spacing: 4) {
                    if let title = config.title {
                        Text(title)
                            .font(.system(size: 16, weight: .bold))
                            .lineLimit(1)
                    }
                    Text(config.content)
                        .font(.system(size: 16))
                }
            }
            .onGeometryChange(for: CGSize.self) { proxy in proxy.size } action: { newValue in
                viewHeight = newValue.height
            }
            .foregroundStyle(foregroundColor)
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: nil, alignment: .topLeading)
            .background { Rectangle().fill(backgroundColor.opacity(0.9)) }
            .shadow(color: .black.opacity(0.25), radius: 3, x: 0, y: 1)
            .blur(radius: animateToast ? 0 : 10)
            .disabled(!animateToast)
            .mask { RoundedRectangle(cornerRadius: 16) }
            .scaleEffect(1, anchor: .init(x: 0.5, y: 0.015))
            .offset(y: offsetY)
            .gesture(
                DragGesture()
                    .onEnded { value in
                        if -value.translation.height > 50, config.closeOnGesture {
                            dismiss()
                        }
                    }
            )
            .onAppear {
                Task {
                    guard !animateToast else { return }
                    withAnimation(.smooth) { animateToast = true }
                    try await Task.sleep(for: .seconds(config.duration.seconds))
                    guard animateToast else { return }
                    dismiss()
                }
            }
        }

        private var offsetY: CGFloat { animateToast ? 10 : -(safeArea.top + viewHeight + 50) }
        private func dismiss() {
            withAnimation(.smooth, completionCriteria: .logicallyComplete) { animateToast = false } completion: { onRemoveView() }
        }
    }
}
