import Foundation
import SwiftUI
import Theming

extension View {
    func agreementCover() -> some View {
        modifier(AgreementModifier())
    }
}

private struct AgreementModifier: ViewModifier {
    @AppStorage("isAgreementAccepted") private var isAgreementAccepted: Bool = false
    @State var path = NavigationPath()
    @State var termsModel = TermModel()
    @Environment(MmsViewModel.self) var vm
    @Environment(\.handleError) var handleError
    @State var webViewUrl: SafariView.Argument? = nil

    func body(content: Content) -> some View {
        content
            .fullScreenCover(
                isPresented: isPresented,
                content: {
                    NavigationStack(path: $path) {
                        AgreementScreen(
                            onAgree: {
                                if vm.isLoggedIn {
                                    termsModel.confirmTerms()
                                } else {
                                    isAgreementAccepted = true
                                }
                            },
                            onClose: { path.append(AgreementDeclinedScreen.Destination()) },
                            onNavToTermsOfUse: { path.append(TermsOfUseScreen.Destination()) },
                            onNavToResponsibleGaming: { path.append(ResponsibleGamingScreen.Destination()) },
                            onNavToSelfExclusion: { webViewUrl = .init(url: "https://osea.pagcor.ph/") },
                            onNavToPagcor: { webViewUrl = .init(url: "https://www.pagcor.ph/regulatory/responsible-gaming.php") }
                        )
                        .agreementDeclinedDestination()
                        .termsOfUseDestination()
                        .responsibleGamingDestination()
                        .safariSheet($webViewUrl)
                    }
                }
            )
            .onConsume(termsModel, handleError) { event in
                switch event {
                case .confirmed:
                    vm.updateLoginState()
                }
            }
    }

    var isPresented: Binding<Bool> {
        Binding(
            get: { vm.isLoggedIn ? !vm.isAgreementAccepted : !isAgreementAccepted },
            set: { value in
                if vm.isLoggedIn {
                    vm.isAgreementAccepted = !value
                } else {
                    isAgreementAccepted = !value
                }
            }
        )
    }
}

private struct AgreementScreen: View {
    private static let termsOfUseURL = "app://terms"
    private static let responsibleGamingURL = "app://responsible"
    private static let selfExclusionURL = "app://self-exclusion"
    private static let pagcorURL = "app://pagcor"

    @State private var showLeaveConfirm: Bool = false
    @State private var isAdult: Bool = false
    @State private var isAgreedToTerms: Bool = false

    var onAgree: () -> Void = {}
    var onClose: () -> Void = {}
    var onNavToTermsOfUse: () -> Void = {}
    var onNavToResponsibleGaming: () -> Void = {}
    var onNavToSelfExclusion: () -> Void = {}
    var onNavToPagcor: () -> Void = {}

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
            case AgreementScreen.termsOfUseURL:
                onNavToTermsOfUse()
                return .handled
            case AgreementScreen.responsibleGamingURL:
                onNavToResponsibleGaming()
                return .handled
            case AgreementScreen.selfExclusionURL:
                onNavToSelfExclusion()
                return .handled
            case AgreementScreen.pagcorURL:
                onNavToPagcor()
                return .handled
            default:
                return .systemAction
            }
        })
        .foregroundStyle(.themeColor(for: .textPrimary))
        .topBar(leadingView: { NavigationButton.close { showLeaveConfirm = true } })
        .confirmationDialog("common_confirm_leaving_title", isPresented: $showLeaveConfirm, titleVisibility: .visible, actions: {
            Button("common_cancel", role: .cancel) {}
            Button("common_leave", role: .destructive) { onClose() }
        }, message: {
            Text("term_agreement_confirm_leaving_description")
        })
    }

    private func agreementString() -> AttributedString {
        var attributed = AttributedString(localized: "term_agreement_4")

        if let range = attributed.range(of: String(localized: "term_agreement_4_terms")) {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = Font.system(size: 14, weight: .bold)
            attributed[range].link = URL(string: AgreementScreen.termsOfUseURL)!
        }

        if let range = attributed.range(of: String(localized: "term_agreement_4_responsible")) {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = Font.system(size: 14, weight: .bold)
            attributed[range].link = URL(string: AgreementScreen.responsibleGamingURL)!
        }

        return attributed
    }

    private func selfExclusionLinkString() -> AttributedString {
        var attributed = AttributedString(localized: "term_agreement_link_1")

        if let range = attributed.range(of: String(localized: "term_agreement_link_1_highlight")) {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = Font.system(size: 14, weight: .bold)
            attributed[range].link = URL(string: AgreementScreen.selfExclusionURL)!
        }

        return attributed
    }

    private func pagcorLinkString() -> AttributedString {
        var attributed = AttributedString(localized: "term_agreement_link_2")

        if let range = attributed.range(of: String(localized: "term_agreement_link_2_highlight")) {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = Font.system(size: 14, weight: .bold)
            attributed[range].link = URL(string: AgreementScreen.pagcorURL)!
        }

        return attributed
    }
}

#Preview {
    AgreementScreen()
        .environment(\.theme, .default)
}
