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

    func body(content: Content) -> some View {
        content
            .fullScreenCover(
                isPresented: Binding(get: { !isAgreementAccepted }, set: { value in isAgreementAccepted = !value }),
                content: {
                    NavigationStack(path: $path) {
                        AgreementScreen(
                            onAgree: { isAgreementAccepted = true },
                            onClose: { path.append(AgreementDeclinedScreen.Destination()) },
                            onNavToTermsOfUse: { path.append(TermsOfUseScreen.Destination()) },
                            onNavToResponsibleGaming: { path.append(ResponsibleGamingScreen.Destination()) }
                        )
                        .agreementDeclinedDestination()
                        .termsOfUseDestination()
                        .responsibleGamingDestination()
                    }
                }
            )
    }
}

private struct AgreementScreen: View {
    private static let termsOfUseURL = "app://terms"
    private static let responsibleGamingURL = "app://responsible"

    @State private var showLeaveConfirm: Bool = false
    @State private var isAdult: Bool = false
    @State private var isAgreedToTerms: Bool = false

    var onAgree: () -> Void = {}
    var onClose: () -> Void = {}
    var onNavToTermsOfUse: () -> Void = {}
    var onNavToResponsibleGaming: () -> Void = {}

    var body: some View {
        Scaffold {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Please read and agree the information below")
                        .themeFont(.title3)
                        .bold()
                    Spacer().height(8)
                    Text("Please read, understand and agree to abide by the terms & conditions.")
                        .themeFont(.callout)
                    Spacer().height(16)

                    Divider()

                    Spacer().height(16)

                    HStack(alignment: .top) {
                        Image(isAdult ? .checkBoxChecked : .checkBoxUnchecked)
                        Text(
                            """
                            “I am over 21 years of age.
                            I am not a government official, or employee connected directly with the operation of the Government or any of its agencies, member of the Armed Forces of the Philippines, including the Army, Navy, Air Force, or the Philippine National Police.
                            I am not a Gaming Employment License (GEL) holder.
                            I am not included in PAGCOR's National Database of Restricted Persons. (NDRP)”
                            """
                        ).themeFont(.callout)
                    }
                    .onTapGesture { isAdult = !isAdult }

                    Spacer().height(16)
                    Divider()

                    Spacer().height(16)

                    HStack(alignment: .top) {
                        Image(isAgreedToTerms ? .checkBoxChecked : .checkBoxUnchecked)

                        Text(clickableString())
                            .font(.callout)
                            .environment(\.openURL, OpenURLAction { url in
                                switch url.absoluteString {
                                case AgreementScreen.termsOfUseURL:
                                    onNavToTermsOfUse()
                                    return .handled
                                case AgreementScreen.responsibleGamingURL:
                                    onNavToResponsibleGaming()
                                    return .handled
                                default:
                                    return .systemAction
                                }
                            })
                    }
                    .onTapGesture { isAgreedToTerms = !isAgreedToTerms }

                    Spacer().height(16)
                    Text("""
                    Fund or credits in the account of player who is found ineligible to play shall mean forfeiture of said fund/credits in favor of the Government.
                    You are prohibited to play in open and public places.
                    """)
                    .themeFont(.callout)
                }
                .padding(.horizontal, 32)

                Spacer().height(16)

                Divider()

                Spacer().height(16)

                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top) {
                        Image(isAdult && isAgreedToTerms ? .checkBoxChecked : .checkBoxUnchecked)
                        Text("I agree to all the above.").themeFont(.callout)
                    }
                    .onTapGesture {
                        let value = !(isAdult && isAgreedToTerms)
                        isAdult = value
                        isAgreedToTerms = value
                    }

                    Spacer().height(32)
                    Button { onAgree() } label: {
                        Text("Continue")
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
        .foregroundStyle(.themeColor(for: .textPrimary))
        .topBar(
            leadingView: {
                NavigationButton(imageResource: .close) { showLeaveConfirm = true }
            }
        )
        .confirmationDialog("Confirm leaving?", isPresented: $showLeaveConfirm, titleVisibility: .visible, actions: {
            Button("Cancel", role: .cancel) {}
            Button("Leave", role: .destructive) { onClose() }
        }, message: {
            Text("You will lose current page. Please read and agree to our Terms of Use and acknowledge on how to game responsibly.")
        })
    }

    private func clickableString() -> AttributedString {
        var attributed = AttributedString("I have read and understood the TERMS OF USE and RESPONSIBLE GAMING.")

        if let range = attributed.range(of: "TERMS OF USE") {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = .body.bold()
            attributed[range].link = URL(string: AgreementScreen.termsOfUseURL)!
        }

        if let range = attributed.range(of: "RESPONSIBLE GAMING") {
            attributed[range].foregroundColor = .primaryDefault
            attributed[range].font = .body.bold()
            attributed[range].link = URL(string: AgreementScreen.responsibleGamingURL)!
        }

        return attributed
    }
}

#Preview {
    AgreementScreen()
        .environment(\.theme, .default)
}
