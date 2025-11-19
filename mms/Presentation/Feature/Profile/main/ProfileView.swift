import shared
import SwiftUI

extension View {
    func profileDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: ProfileView.Destination.self) { _ in
            ProfileView(isDrawerOpen: isDrawerOpen)
                .identityVerificationDestination()
        }
    }
}

struct ProfileView: View {
    struct Destination: Hashable {}

    @Environment(\.backToHome) var backToHome
    @Environment(\.navigator) var navigator
    @Environment(\.enterKyc) var enterKyc
    @Environment(MmsViewModel.self) var mmsViewModel
    @State private var model = ProfileModel()

    @Binding var isDrawerOpen: Bool

    var body: some View {
        ProfileContent(
            isDrawerOpen: $isDrawerOpen,
            memberProfile: model.memberDetails,
            onBackToHome: { backToHome() },
            onNavKyc: { enterKyc((mmsViewModel.playerIdentity as! PlayerIdentity.Member).profile.isMerchantKycQualified) }
        )
        .task { await model.initialize() }
    }
}

private struct ProfileContent: View {
    @Binding var isDrawerOpen: Bool
    let memberProfile: MemberDetails?
    let onBackToHome: () -> Void
    let onNavKyc: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(.accountInfo)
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
                }
            }
            .padding(16)
        }
        .menuTopBar(onTapLogo: { onBackToHome() }, isDrawerOpen: $isDrawerOpen) {
            MenuBalanceView()
        }
    }
}

#Preview {
    ProfileContent(
        isDrawerOpen: .constant(false),
        memberProfile: nil,
        onBackToHome: {},
        onNavKyc: {}
    )
    .environment(\.theme, .default)
}

#Preview {
    ProfileContent(
        isDrawerOpen: .constant(false),
        memberProfile: .init(gameId: "", kycStatus: .pending),
        onBackToHome: {},
        onNavKyc: {}
    )
    .environment(\.theme, .default)
}
