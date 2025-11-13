import Foundation
import SwiftUI

extension View {
    func attachSideDrawer(
        isDrawerOpen: Binding<Bool>,
        selectedNavigationItem: Binding<RootDestination>,
        path: Binding<NavigationPath>
    ) -> some View {
        modifier(SideDrawerModifier(isDrawerOpen: isDrawerOpen, selectedNavigationItem: selectedNavigationItem, path: path))
    }
}

private struct SideDrawerModifier: ViewModifier {
    @Environment(MmsViewModel.self) var vm
    @Binding var isDrawerOpen: Bool
    @Binding var selectedNavigationItem: RootDestination
    @Binding var path: NavigationPath
    func body(content: Content) -> some View {
        content
            .overlay {
                ZStack(alignment: .trailing) {
                    if isDrawerOpen {
                        Color.black.opacity(0.5)
                            .edgesIgnoringSafeArea(.all)
                            .onTapGesture {
                                withAnimation {
                                    isDrawerOpen = false
                                }
                            }
                    }

                    NavigationMenu(
                        isShowing: $isDrawerOpen,
                        rootDestination: selectedNavigationItem,
                        onRootChange: { rootDestination in
                            selectedNavigationItem = rootDestination
                            var transaction = Transaction(animation: .none)
                            transaction.disablesAnimations = true
                            withTransaction(transaction) {
                                path.removeLast(path.count)
                            }
                        },
                        onNavigate: { dest in
                            var transaction = Transaction(animation: .none)
                            transaction.disablesAnimations = true
                            withTransaction(transaction) {
                                path.removeLast(path.count)
                                path.append(dest)
                            }
                        },
                        onLogout: {
                            vm.logout()

                            selectedNavigationItem = .home
                            var transaction = Transaction(animation: .none)
                            transaction.disablesAnimations = true
                            withTransaction(transaction) {
                                path.removeLast(path.count)
                            }
                        }
                    )
                }
            }
    }
}
