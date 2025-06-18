import SwiftUI

extension View {
    func customerServiceFloatingButton(_ isPresented: Bool, _ unreadCount: Int, _ onTapGesture: @escaping () -> Void) -> some View {
        modifier(CustomerServiceFloatingButtonModifier(isPresented: isPresented, unreadCount: unreadCount, onTapGesture: onTapGesture))
    }
}

private struct CustomerServiceFloatingButtonModifier: ViewModifier {
    let isPresented: Bool
    let unreadCount: Int
    let onTapGesture: () -> Void

    func body(content: Content) -> some View {
        content
            .overlay {
                if isPresented {
                    CustomerServiceFloatingButton(unreadCount: unreadCount)
                        .onTapGesture { onTapGesture() }
                }
            }
    }
}

private struct CustomerServiceFloatingButton: View {
    private let initialSpacing: EdgeInsets = .init(top: 0, leading: 0, bottom: 64, trailing: 24)
    @State private var offset: CGSize = .zero
    @State private var viewSize: CGSize = .zero
    @State private var newMessageAnimate: Bool = false
    @GestureState private var dragOffset: CGSize = .zero

    let unreadCount: Int

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ZStack(alignment: .topTrailing) {
                    ZStack { Image(.customerService) }
                        .padding(12)
                        .background { Circle().foregroundColor(.complementaryDefault) }
                        .shadow(color: .complementaryDefault, radius: 5)

                    if unreadCount > 0 {
                        let displayText = if unreadCount > 9 { "9+" } else { "\(unreadCount)" }
                        Text(displayText)
                            .font(.system(size: 12, weight: .bold))
                            .frame(width: 20, height: 20, alignment: .center)
                            .foregroundStyle(.greyScaleWhite)
                            .padding(2)
                            .background { Circle().foregroundColor(.primaryDefault) }
                            .scaleEffect(newMessageAnimate ? 1.2 : 1)
                            .animation(.spring(response: 0.5, dampingFraction: 0.3, blendDuration: 0), value: newMessageAnimate)
                    }
                }
                .overlay { GeometryReader { proxy in Color.clear.onAppear { viewSize = proxy.size } } }
                .padding(initialSpacing)
                .offset(x: offset.width + dragOffset.width, y: offset.height + dragOffset.height)
                .gesture(
                    DragGesture()
                        .updating($dragOffset) { value, state, _ in state = value.translation }
                        .onEnded { offset = clampOffset(offset + $0.translation, screenSize: geometry.size, viewSize: viewSize) }
                )
                .animation(.spring(), value: offset)
                .onChange(of: unreadCount) {
                    newMessageAnimate = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        newMessageAnimate = false
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }
    }

    private func clampOffset(_ offset: CGSize, screenSize: CGSize, viewSize: CGSize) -> CGSize {
        CGSize(
            width: clamp(offset.width, min: -(screenSize.width - viewSize.width - initialSpacing.trailing), max: 0 + initialSpacing.trailing),
            height: clamp(offset.height, min: -(screenSize.height - viewSize.height - initialSpacing.bottom), max: 0 + initialSpacing.bottom)
        )
    }

    private func clamp(_ value: CGFloat, min: CGFloat, max: CGFloat) -> CGFloat {
        Swift.min(Swift.max(value, min), max)
    }
}


#Preview {
    CustomerServiceFloatingButton(unreadCount: 1)
}
