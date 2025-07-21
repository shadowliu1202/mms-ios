import Factory
import shared
import SwiftUI

struct RestrictedAreaScreen: View {
    @EnvironmentObject var servce: OutOfService

    var body: some View {
        RestrictedViewContent()
            .onAppear(perform: { servce.checkPortal() })
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
                servce.checkPortal()
            }
    }
}

private struct RestrictedViewContent: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            HStack(spacing: 0) {
                Image("NavigationIconDev")
                    .padding(.vertical, 16)
                Spacer()
            }
            .padding(.horizontal, 30)

            VStack(alignment: .center, spacing: 0) {
                Spacer()
                Image("Lock2")
                Spacer().height(24)
                Text(
                    "We deeply regret that KTO has restricted the access and not accepting any customers from your area."
                )
                .foregroundColor(.textPrimary)
                .frame(maxWidth: .infinity)
                .font(.system(size: 14, weight: .semibold))
                Spacer()
            }

            .padding(.horizontal, 30)
        }
        .background(.greyScaleDefault)
    }
}

#Preview {
    RestrictedViewContent()
        .preferredColorScheme(.dark)
}
