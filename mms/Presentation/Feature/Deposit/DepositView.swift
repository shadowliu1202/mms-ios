import SwiftUI
import shared

extension View {
    func depositDestination(isDrawerOpen: Binding<Bool>) -> some View {
        navigationDestination(for: DepositView.Destination.self) { _ in
            DepositView(isDrawerOpen: isDrawerOpen)
        }
    }
}

struct DepositView: View {
    struct Destination: Hashable {}
    
    @Environment(MmsViewModel.self) var vm
    @Binding var isDrawerOpen: Bool
    @Environment(\.backToHome) var backToHome
    @Environment(\.enterKyc) var enterKyc

    var body: some View {
        let member = vm.playerIdentity as? PlayerIdentity.Member
        DepositContent(
            isDrawerOpen: $isDrawerOpen,
            member: member,
            onNavKyc: { enterKyc(member!.profile.isMerchantKycQualified) },
            onBackToHome: { backToHome() }
        )
    }
}

private struct DepositContent:View {
    @Binding var isDrawerOpen: Bool
    let member: PlayerIdentity.Member?
    let onNavKyc: () -> Void
    let onBackToHome: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(.lobbyDeposit)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 64, height: 64)
                    .foregroundStyle(.themeColor(for: .primary))

                Spacer().frame(height: 12)

                Text("common_deposit")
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
    DepositView(isDrawerOpen: .constant(false))
        .environment(\.theme, .default)
}
