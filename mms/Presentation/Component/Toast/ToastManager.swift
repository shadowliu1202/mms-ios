import SwiftUI

private let TOAST_TAG_KEY: String = "in_app_toast_tag"
private let TOAST_WINDOW_TAG: Int = 0320

extension View {
    func attachToastWindow() -> some View {
        modifier(ToastWindowModifier())
    }
}

private struct ToastWindowModifier: ViewModifier {
    @State var overlayWindow: UIWindow? = nil

    func body(content: Content) -> some View {
        content
            .onAppear {
                if overlayWindow == nil {
                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                        let window = PassThroughWindow(windowScene: windowScene)
                        window.backgroundColor = .clear
                        window.tag = TOAST_WINDOW_TAG
                        let controller = StatusBarBasedController()
                        controller.view.backgroundColor = .clear
                        window.rootViewController = controller
                        window.isHidden = false
                        window.isUserInteractionEnabled = true
                        overlayWindow = window
                    }
                }
            }
    }

    private class PassThroughWindow: UIWindow {
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            guard let view = super.hitTest(point, with: event) else { return nil }
            return rootViewController?.view == view ? nil : view
        }
    }
}

private class StatusBarBasedController: UIViewController {
    var statusBarStyle: UIStatusBarStyle = .default
    override var preferredStatusBarStyle: UIStatusBarStyle { statusBarStyle }
}

@MainActor
final class ToastManager {
    private init() {}

    static let shared = ToastManager()

    private var activeWindow: UIWindow? {
        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?
            .windows.first { $0.tag == TOAST_WINDOW_TAG }
    }

    private func nextTag() -> Int {
        let prev = UserDefaults.standard.integer(forKey: TOAST_TAG_KEY)
        let next = prev > 2000 ? 1 : prev + 1
        UserDefaults.standard.setValue(next, forKey: TOAST_TAG_KEY)
        return next
    }

    func show(_ config: ToastConfig) {
        guard let window = activeWindow else { return }

        let frame = window.frame
        let safeArea = window.safeAreaInsets
        let tag = nextTag()
        let hostingConfig = UIHostingConfiguration {
            toastView(
                config,
                window: window,
                onRemoveView: {
                    self.removeToastViewFromWindow(tag: tag)
                }
            )
        }
        let view = hostingConfig.makeContentView()
        view.tag = tag
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false

        if case let .top(adaptForDynamicIsland) = config.position,
           window.hasDynamicIsland(),
           adaptForDynamicIsland,
           let controller = window.rootViewController as? StatusBarBasedController
        {
            controller.statusBarStyle = .darkContent
            controller.setNeedsStatusBarAppearanceUpdate()
        }

        add(view, to: window, position: config.position)
    }

    @ViewBuilder
    private func toastView(_ config: ToastConfig, window: UIWindow, onRemoveView: @escaping () -> Void) -> some View {
        let frame = window.frame
        switch config.position {
        case let .top(adaptForDynamicIsland):
            if window.hasDynamicIsland(), adaptForDynamicIsland {
                DynamicIslandToastView(config: config, onRemoveView: onRemoveView)
                    .frame(width: frame.width - 20, height: 120, alignment: .top)
            } else {
                TopToastView(config: config, safeArea: window.safeAreaInsets, onRemoveView: onRemoveView)
                    .frame(width: frame.width - 30, height: nil, alignment: .top)
            }
        case .center:
            CenterToastView(config: config, onToastDismiss: onRemoveView)
                .frame(width: frame.width / 2, height: frame.width / 2)
        }
    }

    private func add(_ view: UIView, to window: UIWindow, position: ToastConfig.Position) {
        guard let root = window.rootViewController?.view else { return }
        root.addSubview(view)

        NSLayoutConstraint.activate([
            view.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            view.topAnchor.constraint(
                equalTo: root.topAnchor,
                constant: position.yOffset(window: window)
            ),
        ])
    }

    private func removeToastViewFromWindow(tag: Int) {
        if let activeWindow = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.windows
            .first(where: { $0.tag == TOAST_WINDOW_TAG })
        {
            if let view = activeWindow.viewWithTag(tag) {
                view.removeFromSuperview()

                if let controller = activeWindow.rootViewController as? StatusBarBasedController, controller.view.subviews.isEmpty {
                    controller.statusBarStyle = .default
                    controller.setNeedsStatusBarAppearanceUpdate()
                }
            }
        }
    }
}

private extension ToastConfig.Position {
    func yOffset(window: UIWindow) -> CGFloat {
        switch self {
        case let .top(adaptForDynamicIsland):
            if adaptForDynamicIsland, window.hasDynamicIsland() {
                -window.safeAreaInsets.top + 5
            } else {
                0
            }

        case .center:
            window.frame.height / 5
        }
    }
}

private extension UIWindow {
    func hasDynamicIsland() -> Bool { safeAreaInsets.top >= 51 }
}
