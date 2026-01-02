import Foundation
import shared
import SwiftUI
import Theming

extension View {
    func agreementCover() -> some View {
        lobbyAgreementModifier()
            .landingAgreementModifier()
    }
}

private extension View {
    func lobbyAgreementModifier() -> some View {
        modifier(LobbyAgreementModifier())
    }

    func landingAgreementModifier() -> some View {
        modifier(LandingAgreementModifier())
    }
}

private struct LobbyAgreementModifier: ViewModifier {
    @Environment(MmsViewModel.self) var vm
    @Environment(\.handleError) var handleError

    @State private var isPresented: Bool = false
    @State private var showLeaveConfirm: Bool = false
    @State private var path = NavigationPath()
    @State private var termsModel = TermModel()

    func body(content: Content) -> some View {
        content
            .onAppear { setIsPresented(by: vm.playerIdentity) }
            .onChange(of: vm.playerIdentity) { setIsPresented(by: vm.playerIdentity) }
            .fullScreenCover(isPresented: $isPresented) {
                AgreementNavigationStack(path: $path) {
                    AgreementContent(
                        onAgree: { termsModel.confirmTerms() },
                        onNavToTermsOfUse: { path.append(TermsOfUseScreen.Destination()) },
                        onNavToResponsibleGaming: { path.append(ResponsibleGamingScreen.Destination()) }
                    )
                    .topBar(leadingView: { NavigationButton.close { showLeaveConfirm = true } })
                    .confirmationDialog(
                        "common_tip_title_warm",
                        isPresented: $showLeaveConfirm,
                        titleVisibility: .visible,
                        actions: {
                            Button("common_cancel", role: .cancel) {}
                            Button("common_leave", role: .destructive) { vm.logout() }
                        },
                        message: {
                            Text("term_agreement_logout_description")
                        }
                    )
                }
            }
            .onConsume(termsModel, handleError) { event in
                switch event {
                case .confirmed:
                    vm.updateLoginState()
                }
            }
    }

    private func setIsPresented(by identity: PlayerIdentity) {
        switch onEnum(of: identity) {
        case .guest:
            isPresented = false
        case let .member(member):
            isPresented = !member.session.isConfirmTerm
        }
    }
}

private struct LandingAgreementModifier: ViewModifier {
    @AppStorage("isAgreementAccepted") private var isAgreementAccepted: Bool = false

    @State private var path = NavigationPath()
    @State private var showLeaveConfirm: Bool = false

    private var isPresented: Binding<Bool> { Binding(get: { !isAgreementAccepted }, set: { value in isAgreementAccepted = !value }) }

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: isPresented) {
                AgreementNavigationStack(path: $path) {
                    AgreementContent(
                        onAgree: { isAgreementAccepted = true },
                        onNavToTermsOfUse: { path.append(TermsOfUseScreen.Destination()) },
                        onNavToResponsibleGaming: { path.append(ResponsibleGamingScreen.Destination()) }
                    )
                    .topBar(leadingView: { NavigationButton.close { showLeaveConfirm = true } })
                    .confirmationDialog(
                        "common_confirm_leaving_title",
                        isPresented: $showLeaveConfirm,
                        titleVisibility: .visible,
                        actions: {
                            Button("common_cancel", role: .cancel) {}
                            Button("common_leave", role: .destructive) { path.append(AgreementDeclinedScreen.Destination()) }
                        },
                        message: {
                            Text("term_agreement_confirm_leaving_description")
                        }
                    )
                }
            }
    }
}

private struct AgreementNavigationStack<Content: View>: View {
    @Binding var path: NavigationPath
    @ViewBuilder let agreementView: () -> Content

    var body: some View {
        NavigationStack(path: $path) {
            agreementView()
                .agreementDeclinedDestination()
                .termsOfUseDestination()
                .responsibleGamingDestination()
        }
    }
}

private struct AgreementContent: View {
    private static let termsOfUseURL = "app://terms"
    private static let responsibleGamingURL = "app://responsible"
    private static let selfExclusionURL = "app://self-exclusion"
    private static let pagcorURL = "app://pagcor"

    @State private var isAdult: Bool = false
    @State private var isAgreedToTerms: Bool = false
    @State private var webViewUrl: SafariView.Argument? = nil

    var onAgree: () -> Void = {}
    var onNavToTermsOfUse: () -> Void = {}
    var onNavToResponsibleGaming: () -> Void = {}

    var body: some View {
        Scaffold {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("term_agreement_1")
                        .themeFont(.title3)
                        .bold()
                    Spacer().height(8)
                    Text("term_agreement_2")
                        .themeFont(.callout)
                    Spacer().height(16)

                    Divider()

                    Spacer().height(16)

                    HStack(alignment: .top) {
                        Image(isAdult ? .checkBoxChecked : .checkBoxUnchecked)
                        Text("term_agreement_3").themeFont(.callout)
                    }
                    .onTapGesture { isAdult = !isAdult }

                    Spacer().height(16)
                    Divider()

                    Spacer().height(16)

                    HStack(alignment: .top) {
                        Image(isAgreedToTerms ? .checkBoxChecked : .checkBoxUnchecked)

                        Text(agreementString())
                            .font(.callout)
                    }
                    .onTapGesture { isAgreedToTerms = !isAgreedToTerms }

                    Spacer().height(16)
                    Text("term_agreement_5")
                        .themeFont(.callout)
                }
                .padding(.horizontal, 32)

                Spacer().height(16)

                Divider()

                Spacer().height(16)

                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top) {
                        Image(isAdult && isAgreedToTerms ? .checkBoxChecked : .checkBoxUnchecked)
                        Text("term_agreement_6").themeFont(.callout)
                    }
                    .onTapGesture {
                        let value = !(isAdult && isAgreedToTerms)
                        isAdult = value
                        isAgreedToTerms = value
                    }

                    Spacer().height(32)

                    Text(selfExclusionLinkString())
                        .themeFont(.callout)

                    Spacer().height(16)

                    Text(pagcorLinkString())
                        .themeFont(.callout)
                    Spacer().height(32)
                    Button { onAgree() } label: {
                        Text("common_continue")
                            .themeFont(.title3)
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.gradient())
                    .disabled(!isAdult || !isAgreedToTerms)
                }
                .padding(.horizontal, 32)
            }
        }
        .environment(\.openURL, OpenURLAction { url in
            switch url.absoluteString {
            case AgreementContent.termsOfUseURL:
                onNavToTermsOfUse()
                return .handled
            case AgreementContent.responsibleGamingURL:
                onNavToResponsibleGaming()
                return .handled
            case AgreementContent.selfExclusionURL:
                webViewUrl = .init(url: "https://osea.pagcor.ph/")
                return .handled
            case AgreementContent.pagcorURL:
                webViewUrl = .init(url: "https://www.pagcor.ph/regulatory/responsible-gaming.php")
                return .handled
            default:
                return .systemAction
            }
        })
        .safariSheet($webViewUrl)
        .foregroundStyle(.themeColor(for: .textPrimary))
    }

    private func agreementString() -> AttributedString {
        var attributed = AttributedString(localized: "term_agreement_4")

        if let range = attributed.range(of: String(localized: "term_agreement_4_terms")) {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = Font.system(size: 14, weight: .bold)
            attributed[range].link = URL(string: AgreementContent.termsOfUseURL)!
        }

        if let range = attributed.range(of: String(localized: "term_agreement_4_responsible")) {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = Font.system(size: 14, weight: .bold)
            attributed[range].link = URL(string: AgreementContent.responsibleGamingURL)!
        }

        return attributed
    }

    private func selfExclusionLinkString() -> AttributedString {
        var attributed = AttributedString(localized: "term_agreement_link_1")

        if let range = attributed.range(of: String(localized: "term_agreement_link_1_highlight")) {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = Font.system(size: 14, weight: .bold)
            attributed[range].link = URL(string: AgreementContent.selfExclusionURL)!
        }

        return attributed
    }

    private func pagcorLinkString() -> AttributedString {
        var attributed = AttributedString(localized: "term_agreement_link_2")

        if let range = attributed.range(of: String(localized: "term_agreement_link_2_highlight")) {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = Font.system(size: 14, weight: .bold)
            attributed[range].link = URL(string: AgreementContent.pagcorURL)!
        }

        return attributed
    }
}

#Preview {
    AgreementContent()
        .environment(\.theme, .default)
}
