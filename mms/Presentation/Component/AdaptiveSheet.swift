import SwiftUI

extension View {
    func adaptiveSheet(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> some View) -> some View {
        modifier(AdaptiveSheetModifier(isPresented: isPresented, sheetContent: content))
    }
}

private struct AdaptiveSheetModifier<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool

    @ViewBuilder let sheetContent:  () -> SheetContent

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    func body(content: Content) -> some View {
        content.sheet(isPresented: $isPresented) {
            Group{
                if horizontalSizeClass == .compact {
                    sheetContent().modifier(SheetModifier())
                } else {
                    sheetContent().modifier(ModalModifier())
                }
            }
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(24)
        }
    }

    private struct ModalModifier: ViewModifier {
        func body(content: Content) -> some View {
            content
                .presentationBackground(Color.clear)
                .padding()
                .background(.regularMaterial)
                .clipShape(.rect(cornerRadius: 15))
        }
    }

    private struct SheetModifier: ViewModifier {
        @State private var presentationDetents: Set<PresentationDetent> = [.medium]
        @State private var selectedPresentationDetent: PresentationDetent = .medium

        func body(content: Content) -> some View {
            ScrollView {
                content
                    .presentationDetents(presentationDetents, selection: $selectedPresentationDetent)
                    .onGeometryChange(for: CGSize.self) { proxy in
                        proxy.size
                    } action: { newValue in
                        presentationDetents.insert(.height(newValue.height))
                        selectedPresentationDetent = .height(newValue.height)
                    }
                    .transaction { transaction in
                        transaction.addAnimationCompletion(criteria: .removed) {
                            presentationDetents = [selectedPresentationDetent]
                        }
                    }
            }
            .scrollDisabled(true)
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }
}
