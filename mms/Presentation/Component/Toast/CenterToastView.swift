import SwiftUI

extension ToastManager {
    struct CenterToastView: View {
        let config: ToastConfig
        let onToastDismiss: () -> Void

        @State private var animateToast: Bool = false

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
            VStack(spacing: 4) {
                Image(config.image)
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: 40, height: 40)
                
                if let title = config.title {
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                }
                
                Text(config.content)
                    .font(.system(size: 16, weight: .bold))
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(foregroundColor)
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { RoundedRectangle(cornerRadius: 16).fill(backgroundColor.opacity(0.9)) }
            .opacity(animateToast ? 1 : 0)
            .animation(.default, value: animateToast)
            .disabled(!animateToast)
            .mask { Rectangle() }
            .onTapGesture { if config.closeOnGesture { dismiss() } }
            .onAppear {
                Task {
                    guard !animateToast else { return }
                    withAnimation { animateToast = true }
                    try await Task.sleep(for: .seconds(config.duration.seconds))
                    guard animateToast else { return }
                    dismiss()
                }
            }
        }

        private func dismiss() {
            withAnimation(.smooth, completionCriteria: .logicallyComplete) { animateToast = false } completion: { onToastDismiss() }
        }
    }
}
