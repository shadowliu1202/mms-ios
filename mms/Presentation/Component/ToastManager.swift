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
    enum Duration {
        case short, long

        var seconds: Double {
            switch self {
            case .short: 2
            case .long: 3.5
            }
        }
    }

    enum Position {
        case top(adaptForDynamicIsland: Bool)
        case center

        fileprivate func yOffset(frame: CGRect, safeArea: UIEdgeInsets) -> CGFloat {
            switch self {
            case let .top(adaptForDynamicIsland):
                let hasIsland = adaptForDynamicIsland && safeArea.top >= 51
                return if hasIsland {
                    (-(frame.height - safeArea.top) / 2) + 11
                } else {
                    
                    (-(frame.height ) / 2) + safeArea.top
                }

            case .center:
                return 0
            }
        }
    }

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

    func show(
        position: Position = .top(adaptForDynamicIsland: false),
        backgroundColor: Color = .black,
        duration: Duration = .long,
        closeOnGesture: Bool = true,
        @ViewBuilder content: @escaping () -> some View
    ) {
        guard let window = activeWindow else { return }

        let frame = window.frame
        let safeArea = window.safeAreaInsets
        let tag = nextTag()
        let hasIsland = if case let .top(adaptForDynamicIsland: flag) = position {
            flag && safeArea.top >= 51
        } else {
            false
        }

        let view = toastView(
            for: position,
            backgroundColor: backgroundColor,
            tag: tag,
            duration: duration,
            closeOnGesture: closeOnGesture,
            safeArea: safeArea,
            hasIsland: hasIsland,
            frame: frame,
            content: content
        )

        if hasIsland, let controller = window.rootViewController as? StatusBarBasedController {
            controller.statusBarStyle = .darkContent
            controller.setNeedsStatusBarAppearanceUpdate()
        }

        add(view, to: window, position: position, frame: frame, safeArea: safeArea, hasIsland: hasIsland)
    }

    private func toastView(
        for position: Position,
        backgroundColor: Color,
        tag: Int,
        duration: Duration,
        closeOnGesture: Bool,
        safeArea: UIEdgeInsets,
        hasIsland: Bool,
        frame: CGRect,
        @ViewBuilder content: @escaping () -> some View
    ) -> UIView {
        let host = switch position {
        case .top:
            AnyView(
                AnimatedTopToastView(
                    backgroundColor: backgroundColor,
                    content: content(),
                    safeArea: safeArea,
                    tag: tag,
                    adaptForDynamicIsland: hasIsland,
                    timeout: duration.seconds,
                    swipeToClose: closeOnGesture
                )
                .frame(
                    width: frame.width - (hasIsland ? 20 : 30),
                    height: hasIsland ? 120 : nil,
                    alignment: .top
                )
            )
        case .center:
            AnyView(
                AnimatedCenterToastView(
                    backgroundColor: backgroundColor,
                    content: content(),
                    tag: tag,
                    timeout: duration.seconds,
                    tapToClose: closeOnGesture
                )
                .frame(
                    width: frame.width / 2,
                    height: frame.width / 2
                )
            )
        }

        let config = UIHostingConfiguration { host }
        let view = config.makeContentView()
        view.tag = tag
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }

    private func add(
        _ view: UIView,
        to window: UIWindow,
        position: Position,
        frame: CGRect,
        safeArea: UIEdgeInsets,
        hasIsland _: Bool
    ) {
        guard let root = window.rootViewController?.view else { return }
        root.addSubview(view)

        NSLayoutConstraint.activate([
            view.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            view.centerYAnchor.constraint(equalTo: root.centerYAnchor, constant: position.yOffset(frame: frame, safeArea: safeArea)),
        ])
    }
}

private struct AnimatedTopToastView<Content: View>: View {
    var backgroundColor: Color
    var content: Content
    var safeArea: UIEdgeInsets
    var tag: Int
    var adaptForDynamicIsland: Bool
    var timeout: CGFloat
    var swipeToClose: Bool

    @State private var animateToast: Bool = false

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: adaptForDynamicIsland ? .infinity : nil, alignment: .topLeading)
            .background { Rectangle().fill(backgroundColor) }
            .shadow(color: .black.opacity(0.25), radius: 3, x: 0, y: 1)
            .blur(radius: animateToast ? 0 : 10)
            .disabled(!animateToast)
            .mask {
                if adaptForDynamicIsland {
                    GeometryReader { geometry in
                        let size = geometry.size
                        let radius = size.height / 2
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                    }
                } else {
                    RoundedRectangle(cornerRadius: 16)
                }
            }
            .scaleEffect(adaptForDynamicIsland ? (animateToast ? 1 : 0.01) : 1, anchor: .init(x: 0.5, y: 0.015))
            .offset(y: offsetY)
            .gesture(
                DragGesture()
                    .onEnded { value in
                        if -value.translation.height > 50, swipeToClose {
                            dismiss()
                        }
                    }
            )
            .onAppear {
                Task {
                    guard !animateToast else { return }
                    withAnimation(.smooth) {
                        animateToast = true
                    }

                    try await Task.sleep(for: .seconds(timeout < 1 ? 1 : timeout))

                    guard animateToast else { return }

                    dismiss()
                }
            }
    }

    private var offsetY: CGFloat {
        if adaptForDynamicIsland {
            return 0
        }

        return animateToast ? 10 : -(safeArea.top + 130)
    }

    private func dismiss() {
        withAnimation(.smooth, completionCriteria: .logicallyComplete) {
            animateToast = false
        } completion: {
            removeToastViewFromWindow(tag: tag)
        }
    }
}

private struct AnimatedCenterToastView<Content: View>: View {
    var backgroundColor: Color
    var content: Content
    var tag: Int
    var timeout: CGFloat
    var tapToClose: Bool

    @State private var animateToast: Bool = false

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { RoundedRectangle(cornerRadius: 16).fill(backgroundColor) }
            .opacity(animateToast ? 1 : 0)
            .animation(.default, value: animateToast)
            .disabled(!animateToast)
            .mask { Rectangle() }
            .onTapGesture { if tapToClose { dismiss() } }
            .onAppear {
                Task {
                    guard !animateToast else { return }
                    withAnimation {
                        animateToast = true
                    }

                    try await Task.sleep(for: .seconds(timeout < 1 ? 1 : timeout))

                    guard animateToast else { return }

                    dismiss()
                }
            }
    }

    private func dismiss() {
        withAnimation(completionCriteria: .logicallyComplete) {
            animateToast = false
        } completion: {
            removeToastViewFromWindow(tag: tag)
        }
    }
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
