import shared
import SwiftUI

extension View {
    func profileDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: ProfileView.Destination.self) { _ in
            ProfileView(isDrawerOpen: isDrawerOpen)
                .identityVerificationDestination()
                .resetPasswordDestination()
                .oldEmailDestination()
                .newEmailDestination()
        }
    }
}

struct ProfileView: View {
    struct Destination: Hashable {}

    @Environment(\.backToHome) var backToHome
    @Environment(\.navigator) var navigator
    @Environment(\.enterKyc) var enterKyc
    @Environment(\.handleError) var handleError
    @Environment(MmsViewModel.self) var mmsViewModel
    @Environment(\.configuration) var config
    @State private var model = ProfileModel()

    @Binding var isDrawerOpen: Bool

    var body: some View {
        ProfileContent(
            isDrawerOpen: $isDrawerOpen,
            memberProfile: model.memberDetails,
            onBackToHome: { backToHome() },
            onNavKyc: { enterKyc((mmsViewModel.playerIdentity as! PlayerIdentity.Member).profile.isMerchantKycQualified) },
            navigateToSetUpNewEmail: { navigator.append(NewEmailConfirmationView.Destination(hasOldEmail: false)) },
            navigateToVerifyOldEmail: { navigator.append(OldEmailConfirmationView.Destination(email: $0)) },
            navigateToChangePassword: { navigator.append(ResetPasswordRequestView.Destination()) }
        )
        .taskOnConnect { await model.initialize() }
        .onConsume(model, handleError)
    }
}

private struct ProfileContent: View {
    private static let PasswordText: String = "*********"
    @Environment(\.brandDateFormatter) var formatter

    @State var isGameIdDescriptionShow: Bool = false
    @State var isConfirmSetUpNewEmailShow: Bool = false

    @Binding var isDrawerOpen: Bool

    let memberProfile: MemberDetails?
    let onBackToHome: () -> Void
    let onNavKyc: () -> Void
    let navigateToSetUpNewEmail: () -> Void
    let navigateToVerifyOldEmail: (String) -> Void
    let navigateToChangePassword: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(.Module.accountInfo)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 64, height: 64)
                    .foregroundStyle(.themeColor(for: .primary))

                Spacer().frame(height: 12)

                Text("accinfo_account")
                    .themeFont(.title)
                    .foregroundStyle(.themeColor(for: .textPrimary))
                    .bold()

                Spacer().frame(height: 32)

                LoadingContainer(memberProfile) { memberProfile in
                    KycStatusView(status: memberProfile.kycStatus)
                        .onTapGesture {
                            if [KycStatus.pending, KycStatus.pendingResubmit].contains(memberProfile.kycStatus) {
                                onNavKyc()
                            }
                        }

                    Spacer().frame(height: 32)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("accinfo_account_information")
                            .themeFont(.body)
                            .foregroundStyle(.themeColor(for: .textSecondary))
                            .bold()
                        Divider()
                        item(
                            title: "accinfo_game_id",
                            content: Text(convertDisplayText(memberProfile.gameId)),
                            trailingView: {
                                Image(.Segment.help)
                                    .resizable()
                                    .frame(width: 24, height: 24)
                                    .onTapGesture { isGameIdDescriptionShow = true }
                            }
                        )
                        Divider()
                        item(
                            title: "accinfo_phone",
                            content: Text(convertDisplayText(memberProfile.contact.mobile))
                        )
                        Divider()
                        let hasMail = memberProfile.contact.email != nil && !memberProfile.contact.email!.isEmpty
                        let mailText = if hasMail {
                            Text(memberProfile.contact.email!)
                        } else {
                            Text("accinfo_email_empty")
                                .foregroundStyle(.themeColor(for: .statusWarning))
                        }
                        item(
                            title: "common_email",
                            content: mailText,
                            trailingView: {
                                Image(.chevronRight)
                                    .renderingMode(.template)
                                    .resizable()
                                    .foregroundStyle(.themeColor(for: .textPrimary))
                                    .frame(width: 24, height: 24)
                            }
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if hasMail {
                                isConfirmSetUpNewEmailShow = true
                            } else {
                                navigateToSetUpNewEmail()
                            }
                        }
                        Divider()
                        item(
                            title: "common_password",
                            content: Text(verbatim: ProfileContent.PasswordText),
                            trailingView: {
                                Image(.chevronRight)
                                    .renderingMode(.template)
                                    .resizable()
                                    .foregroundStyle(.themeColor(for: .textPrimary))
                                    .frame(width: 24, height: 24)
                            }
                        )
                        .contentShape(Rectangle())
                        .onTapGesture { navigateToChangePassword() }

                        Divider()
                    }
                    .padding(.horizontal, 16)

                    Spacer().frame(height: 32)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("accinfo_personal_information")
                            .themeFont(.body)
                            .foregroundStyle(.themeColor(for: .textSecondary))
                            .bold()
                        Divider()
                        item(
                            title: "common_first_name",
                            content: Text(convertDisplayText(memberProfile.personalInfo.firstName))
                        )
                        Divider()
                        item(
                            title: "common_last_name",
                            content: Text(convertDisplayText(memberProfile.personalInfo.lastName))
                        )
                        Divider()
                        item(
                            title: "accinfo_address",
                            content: Text(convertDisplayText(memberProfile.personalInfo.address))
                        )
                        Divider()
                        let birthdayText =
                            if let birthday = memberProfile.personalInfo.birthday { formatter.format(birthday, using: .date) } else { "" }
                        item(
                            title: "common_birthday",
                            content: Text(convertDisplayText(birthdayText))
                        )
                        Divider()
                        item(
                            title: "accinfo_nationality",
                            content: Text(convertDisplayText(memberProfile.personalInfo.nationality))
                        )
                        Divider()
                        item(
                            title: "accinfo_occupation",
                            content: Text(convertDisplayText(occupationText(memberProfile.personalInfo.occupation)))
                        )
                        Divider()
                        item(
                            title: "accinfo_source_of_income",
                            content: Text(convertDisplayText(incomeText(memberProfile.personalInfo.incomeSource)))
                        )
                        Divider()
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(16)
        }
        .menuTopBar(onTapLogo: { onBackToHome() }, isDrawerOpen: $isDrawerOpen) 
        .confirmationDialog(
            "accinfo_setup_new_email_popup",
            isPresented: $isConfirmSetUpNewEmailShow,
            titleVisibility: .visible
        ) {
            Button("common_confirm", role: .destructive) { navigateToVerifyOldEmail(memberProfile!.contact.email!) }
        } message: {
            Text("accinfo_setup_new_email_popup_content")
        }
        .adaptiveSheet(isPresented: $isGameIdDescriptionShow) {
            ZStack(alignment: .top) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Image(.Segment.help)

                        Spacer().height(16)

                        Text("accinfo_game_id")
                            .themeFont(.title2)
                            .bold()

                        Spacer().height(8)
                        Text("accinfo_gameid_info")
                            .themeFont(.body)
                            .lineSpacing(8)
                            .opacity(0.75)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(32)
                }
                HStack(spacing: 0) {
                    Spacer()
                    NavigationButton.close { isGameIdDescriptionShow = false }
                }
                .padding(12)
            }
            .interactiveDismissDisabled()
        }
    }

    @ViewBuilder
    func item(
        title: LocalizedStringKey,
        content: Text,
        trailingView: () -> some View = { EmptyView() },
    ) -> some View {
        HStack(spacing: 4) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .themeFont(.callout)
                    .foregroundStyle(.themeColor(for: .textSecondary))

                content
                    .themeFont(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(.themeColor(for: .textSecondary))
            }
            Spacer()
            trailingView()
        }
    }

    private func convertDisplayText(_ text: String?) -> String {
        if let text, !text.isEmpty {
            text
        } else {
            "-"
        }
    }

    private func occupationText(_ value: PersonalInfo.Occupation?) -> String {
        let text: String? = switch value {
        case .default, nil:
            nil
        case .employed:
            String(localized: "accinfo_occupation_employed")
        case .selfEmployed:
            String(localized: "accinfo_occupation_self_employed")
        case .freelance:
            String(localized: "accinfo_occupation_freelance")
        }
        return convertDisplayText(text)
    }

    private func incomeText(_ value: PersonalInfo.IncomeSource?) -> String? {
        let text: String? = switch value {
        case .default, nil:
            nil
        case .salary:
            String(localized: "accinfo_income_salary")
        case .businessIncome:
            String(localized: "accinfo_income_business_income")
        case .investment:
            String(localized: "accinfo_income_investment")
        case .personalSavings:
            String(localized: "accinfo_income_personal_savings")
        case .pension:
            String(localized: "accinfo_income_pension")
        }
        return convertDisplayText(text)
    }
}

#Preview {
    ProfileContent(
        isDrawerOpen: .constant(false),
        memberProfile: nil,
        onBackToHome: {},
        onNavKyc: {},
        navigateToSetUpNewEmail: {},
        navigateToVerifyOldEmail: { _ in },
        navigateToChangePassword: {}
    )
    .environment(\.theme, .default)
}

#Preview {
    ProfileContent(
        isDrawerOpen: .constant(false),
        memberProfile: .init(
            gameId: "12345678",
            contact: .init(email: nil, mobile: "9999999999"),
            personalInfo: .init(
                firstName: "KK",
                lastName: "NM",
                address: "VNHDF",
                birthday: KInstant.companion.DISTANT_FUTURE,
                nationality: "AAAA",
                occupation: .employed,
                incomeSource: .businessIncome
            ),
            kycStatus: .pending
        ),
        onBackToHome: {},
        onNavKyc: {},
        navigateToSetUpNewEmail: {},
        navigateToVerifyOldEmail: { _ in },
        navigateToChangePassword: {}
    )
    .environment(\.theme, .default)
}
