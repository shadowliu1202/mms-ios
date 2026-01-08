import shared
import SwiftUI

extension View {
    func withdrawalDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: WithdrawalView.Destination.self) { _ in
            WithdrawalView(isDrawerOpen: isDrawerOpen)
        }
    }
}

struct WithdrawalView: View {
    struct Destination: Hashable {}

    @Environment(MmsViewModel.self) var vm
    @Binding var isDrawerOpen: Bool
    @Environment(\.backToHome) var backToHome
    @Environment(\.enterKyc) var enterKyc

    var body: some View {
        let member = vm.playerIdentity as? PlayerIdentity.Member
        WithdrawalContentView(
            isDrawerOpen: $isDrawerOpen,
            member: member,
            onNavKyc: { enterKyc(member!.profile.isMerchantKycQualified) },
            onBackToHome: { backToHome() }
        )
    }
}

private struct WithdrawalContentView: View {
    @Binding var isDrawerOpen: Bool
    let member: PlayerIdentity.Member?
    let onNavKyc: () -> Void
    let onBackToHome: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(.Module.withdrawal)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 64, height: 64)
                    .foregroundStyle(.themeColor(for: .primary))

                Spacer().frame(height: 12)

                Text("common_withdrawal")
                    .themeFont(.title)
                    .bold()
                    .foregroundStyle(.themeColor(for: .textPrimary))

                Spacer().frame(height: 32)

                if let member, member.profile.kycStatus != .verified {
                    KycStatusView(status: member.profile.kycStatus)
                        .onTapGesture {
                            if [KycStatus.pending, KycStatus.pendingResubmit].contains(member.profile.kycStatus) {
                                onNavKyc()
                            }
                        }
                } else {
                    Text("TODO: Verified Content")
                }
            }
            .padding(16)
        }
        .menuTopBar(onTapLogo: { onBackToHome() }, isDrawerOpen: $isDrawerOpen)
    }
}

#Preview {
    WithdrawalContentView(
        isDrawerOpen: .constant(false),
        member: .init(
            profile: .init(
                gameId: "",
                displayId: "",
                realName: "",
                level: 1,
                exp: Percentage(percent: 0),
                autoUseCoupon: true,
                contact: .init(email: nil, mobile: nil),
                isMerchantKycQualified: true,
                isFirstDepositDone: true,
                isPasswordExpired: false,
                kycStatus: .pending
            ),
            session: .init(isConfirmTerm: false)
        ),
        onNavKyc: {},
        onBackToHome: {}
    )
    .environment(\.theme, .default)
}
