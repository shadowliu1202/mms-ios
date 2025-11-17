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
    @Environment(\.enterProfile) var enterProfile

    var body: some View {
        WithdrawalContentView(
            isDrawerOpen: $isDrawerOpen,
            kycStatus: (vm.playerIdentity as? PlayerIdentity.Member)?.profile.kycStatus,
            onNavKyc: { enterProfile(.init(enterSubpage: .kyc)) },
            onBackToHome: { backToHome() }
        )
    }
}

private struct WithdrawalContentView: View {
    @Binding var isDrawerOpen: Bool
    let kycStatus: KycStatus?
    let onNavKyc: () -> Void
    let onBackToHome: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(.withdrawal)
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

                if let kycStatus, kycStatus != .verified {
                    KycStatusView(status: kycStatus)
                        .onTapGesture { onNavKyc() }
                } else {
                    Text("TODO: Verified Content")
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
    WithdrawalContentView(
        isDrawerOpen: .constant(false),
        kycStatus: .pending,
        onNavKyc: {},
        onBackToHome: {}
    )
    .environment(\.theme, .default)
}
