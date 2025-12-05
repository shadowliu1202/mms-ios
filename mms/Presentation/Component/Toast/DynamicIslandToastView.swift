import SwiftUI

extension ToastManager {
    struct DynamicIslandToastView: View {
        let config: ToastConfig
        let onRemoveView: () -> Void

        @State private var animateToast: Bool = false

        var body: some View {
            let color: Color = switch config.type {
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
            HStack(alignment: .top, spacing: 8) {
                Image(config.image)
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(color)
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
            .padding(.top, 18)
            .foregroundStyle(.white)
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background { Rectangle().fill(.black) }
            .shadow(color: .black.opacity(0.25), radius: 3, x: 0, y: 1)
            .blur(radius: animateToast ? 0 : 10)
            .disabled(!animateToast)
            .mask {
                GeometryReader { geometry in
                    let size = geometry.size
                    let radius = size.height / 2
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                }
            }
            .scaleEffect(animateToast ? 1 : 0.01, anchor: .init(x: 0.5, y: 0.015))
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

        private func dismiss() {
            withAnimation(.smooth, completionCriteria: .logicallyComplete) { animateToast = false } completion: { onRemoveView() }
        }
    }

}
