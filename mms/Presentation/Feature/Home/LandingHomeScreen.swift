import Foundation
import shared
import SwiftUI
import Theming
import WrappingHStack

struct LandingHomeScreen: View {
    @Binding var isDrawerOpen: Bool
    @Environment(MmsViewModel.self) var vm
    @Environment(\.navigator) var navigator
    @State var isLoginPresented: Bool = false

    let onRootDestinationChange: (RootDestination) -> Void

    var body: some View {
        LandingHomeContent(
            isDrawerOpen: $isDrawerOpen,
            onRegister: { navigator.append(RegisterStep1View.Destination()) },
            onLogin: { withAnimation { isLoginPresented = true } },
            onRootDestinationChange: { onRootDestinationChange($0) },
            onNavigateToResponsibleGaming: { navigator.append(ResponsibleGamingScreen.Destination()) },
            onNavigateToPrivacyPolicy: { navigator.append(PrivacyPolicyScreen.Destination()) },
            onNavigateToTermsOfUse: { navigator.append(TermsOfUseScreen.Destination()) }
        )
    }
}

private struct LandingHomeContent: View {
    @Binding var isDrawerOpen: Bool
    @State var isCollapsed: Bool = false
    var onRegister: () -> Void = {}
    var onLogin: () -> Void = {}
    var onRootDestinationChange: (RootDestination) -> Void = { _ in }
    var onNavigateToResponsibleGaming: () -> Void = {}
    var onNavigateToPrivacyPolicy: () -> Void = {}
    var onNavigateToTermsOfUse: () -> Void = {}

    var body: some View {
        Scaffold(isScrollable: false) {
            ScrollView {
                LazyVStack(spacing: 0) {
                    createAccountBanner()
                    sbkBanner()
                    slotCasinoBanner()
                    termsLink()
                }
            }
        }
        .menuTopBar(
            displayLogo: isCollapsed,
            isDrawerOpen: $isDrawerOpen,
            trailingView: { topBarButtons() }
        )
    }

    @ViewBuilder
    private func topBarButtons() -> some View {
        if isCollapsed {
            Button(action: { onRegister() }) {
                Text("common_register")
                    .padding(8)
                    .themeFont(.callout)
            }
            .buttonStyle(RegisterButtonStyle())
        }

        Button(action: { onLogin() }) {
            Text("common_login")
                .padding(8)
                .themeFont(.callout)
        }
        .buttonStyle(LoginMenuButtonStyle())
    }

    @ViewBuilder
    private func createAccountBanner() -> some View {
        VStack(spacing: 0) {
            Spacer().height(32)
            Image(.logoFull)
            Spacer().height(16)
            Text("The Philippines’ First Choice for Sports!")
                .multilineTextAlignment(.center)
                .foregroundStyle(.themeColor(for: .textPrimary))
                .themeFont(.largeTitle)
                .italic()
                .bold()
            Spacer().height(8)
            Text("Here, you can enjoy sports betting, slot games, and a wide variety of high-quality casino games!")
                .multilineTextAlignment(.center)
                .foregroundStyle(.themeColor(for: .textPrimary))
                .themeFont(.body)
            Spacer().height(32)
            Button { onRegister() }
                label: {
                    Text("landing_006")
                        .themeFont(.headline)
                        .bold()
                        .padding(12)
                }
                .buttonStyle(.gradient)
                .disabled(isCollapsed)
                .opacity(isCollapsed ? 0 : 1)
                .overlay {
                    GeometryReader { proxy in
                        let topBarHeight: CGFloat = 126
                        let yPosition = proxy.frame(in: .global).minY
                        Color.clear.onChange(of: yPosition) {
                            withAnimation {
                                isCollapsed = yPosition < topBarHeight
                            }
                        }
                    }
                }

            Spacer().height(48)
        }
        .padding(.horizontal, 32)
    }

    @ViewBuilder
    private func sbkBanner() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("landing_001")
                .themeFont(.title)
                .bold()
                .italic()
            Spacer().height(8)
            Text("landing_002")
                .themeFont(.body)
            Spacer().height(16)
            Image(.landingProductSbk)
                .resizable()
                .scaledToFit()
                .onTapGesture { onRootDestinationChange(.sbk) }
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .foregroundStyle(.themeColor(for: .onPrimary))
        .background(.themeColor(for: .primary))
    }

    @ViewBuilder
    private func slotCasinoBanner() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("landing_003")
                .themeFont(.title)
                .bold()
                .italic()
            Spacer().height(8)
            Text("landing_004")
                .themeFont(.body)
            Spacer().height(16)
            Image(.landingProductSlot)
                .resizable()
                .scaledToFit()
                .onTapGesture { onRootDestinationChange(.slot) }

            Spacer().height(16)
            Image(.landingProductCasino)
                .resizable()
                .scaledToFit()
                .onTapGesture { onRootDestinationChange(.casino) }
        }
        .frame(maxWidth: .infinity)
        .padding(32)
    }

    @ViewBuilder
    private func termsLink() -> some View {
        WrappingHStack(alignment: .leading, horizontalSpacing: 4, verticalSpacing: 4) {
            Button { onNavigateToResponsibleGaming() } label: { Text("term_responsible_gaming_1") }
            Divider()
            Button { onNavigateToPrivacyPolicy() } label: { Text("term_privacy_policy_1") }
            Divider()
            Button { onNavigateToTermsOfUse() } label: { Text("term_terms_of_use_1") }
        }
        .themeFont(.footnote)
        .padding(.horizontal, 32)
    }
}

private struct LoginMenuButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled: Bool

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .foregroundStyle(.themeColor(for: .textPrimary))
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(.clear)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.themeColor(for: .border), lineWidth: 1)
                    }
                    .opacity(isEnabled ? 1.0 : 0.5)
                    .shadow(color: .black.opacity(0.25), radius: 1.5, x: 0, y: 1)
            )
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

private struct RegisterButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled: Bool

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .foregroundStyle(.themeColor(for: .onPrimary))
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(.clear)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.themeColor(for: .primary))
                            .stroke(.themeColor(for: .border), lineWidth: 1)
                    }
                    .opacity(isEnabled ? 1.0 : 0.5)
                    .shadow(color: .black.opacity(0.25), radius: 1.5, x: 0, y: 1)
            )
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

#Preview {
    LandingHomeContent(isDrawerOpen: .constant(false))
        .environment(\.theme, .default)
}
