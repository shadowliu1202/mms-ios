import CocoaLumberjackSwift
import Combine
import Factory
import shared
import SwiftUI

struct PortalMaintenanceScreen: View {
    let maintainSecond: Int
    @Environment(\.handleError) var handleError
    @StateObject private var maintenance: PortalMaintenance = .init()
    @EnvironmentObject var servce: OutOfService

    var body: some View {
        PortalMaintenanceView(
            remainSeconds: maintainSecond,
            supportEmail: maintenance.supportEmail,
            onMaintenanceFinished: { servce.backToNormal() }
        )
        .onConsume(maintenance, handleError) { event in
            switch event {
            case .isMaintenanceOver:
                maintenance.stop()
                servce.backToNormal()
            }
        }
    }
}

struct PortalMaintenanceView: View {
    @State var remainSeconds: Int? = nil
    let supportEmail: String

    var onMaintenanceFinished: () -> Void = {}

    @State private var cancelTimer = false

    var body: some View {
        VStack(spacing: 0) {
            Image("全站維護")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .overlay(
                    GeometryReader { geometry in
                        HStack(spacing: 12) {
                            let hour = String(format: "%02d", (remainSeconds ?? 0) / 3600)
                            let minute = String(format: "%02d", ((remainSeconds ?? 0) / 60) % 60)
                            let seconds = String(format: "%02d", (remainSeconds ?? 0) % 60)
                            TimerView(currentTime: hour, timeUnit: "h")
                            TimerView(currentTime: minute, timeUnit: "m")
                            TimerView(currentTime: seconds, timeUnit: "s")
                        }
                        .position(x: geometry.size.width * 0.51, y: geometry.size.height * 0.52)
                    },
                    alignment: .center
                )

            Spacer().height(40)

            Text(
                LocalizedStringKey(
                    "common_maintenance_description_parameterize \(Text("common_kto").foregroundColor(.primaryDefault))"
                )
            )
            .foregroundColor(.textPrimary)
            .font(.system(size: 24, weight: .semibold))
            .multilineTextAlignment(.center)

            Spacer().height(24)

            Text("common_all_maintenance")
                .foregroundColor(.textPrimary)
                .font(.system(size: 18, weight: .semibold))
                .multilineTextAlignment(.center)

            Spacer().height(40)

            Text("common_cs_email_description")
                .font(.system(size: 14, weight: .semibold))
                .multilineTextAlignment(.center)

            Spacer().height(8)

            createEmailLink()

            Spacer()
        }
        .navigationBarHidden(true)
        .padding(.horizontal, 30)
        .background(.greyScaleDefault)
        .onTimer(every: 1, cancelTrigger: cancelTimer) { _ in
            guard let seconds = remainSeconds else { return }
            if seconds > 0 {
                remainSeconds = seconds - 1
            } else {
                cancelTimer = true
                onMaintenanceFinished()
            }
        }
    }

    @ViewBuilder
    private func createEmailLink() -> some View {
        if let url = tryTrimmedEmailURL(from: supportEmail) {
            Link(destination: url, label: {
                Text(supportEmail)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primaryDefault)
            })
        }
    }

    private func tryTrimmedEmailURL(from email: String) -> URL? {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedEmail.isEmpty else { return nil }
        return .init(string: "mailto:\(trimmedEmail)")
    }
}

private struct TimerView: View {
    let currentTime: String
    let timeUnit: String

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            Text(currentTime)
                .foregroundColor(.textPrimary)
                .font(.system(size: 32, weight: .semibold))
                .alignmentGuide(.bottom) { d in d[.firstTextBaseline] }
            Text(timeUnit)
                .foregroundColor(.textPrimary)
                .font(.system(size: 12, weight: .semibold))
                .alignmentGuide(.bottom) { d in d[.firstTextBaseline] }
        }
    }
}

#Preview {
    PortalMaintenanceView(
        remainSeconds: 1000,
        supportEmail: "support@testemail.com"
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}

final class PortalMaintenance: ComposeObservableObject<PortalMaintenance.Event> {
    enum Event {
        case isMaintenanceOver
    }

    @ObservationIgnored @Injected(\.portalAdapter) var portalAdapter

    private static var networkDelayGap = 10

    @Published var supportEmail: String = ""
    @Published var remainSeconds: Int? = nil

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private var cancellables = Set<AnyCancellable>()

    override init() {
        super.init()

        timer.asyncMap { [portalAdapter] _ in
            return try await portalAdapter.getPortalStatus()
        }
        .eraseToAnyPublisher()
        .sink { _ in } receiveValue: { [unowned self] portal in
            switch onEnum(of: portal) {
            case let .allPortal(remain):
                guard let leftSecond = remain.leftSecond else { return }
                if let seconds = remainSeconds {
                    if abs(Int(truncating: leftSecond) - seconds) > PortalMaintenance.networkDelayGap {
                        remainSeconds = Int(truncating: leftSecond)
                    }
                } else {
                    remainSeconds = Int(truncating: leftSecond)
                }
            case .product:
                remainSeconds = 0
                publisher = .event(.isMaintenanceOver)
            }
        }
        .store(in: &cancellables)

        Task { @MainActor in
            supportEmail = try await portalAdapter.getCustomerServiceEmail()
        }
    }

    func stop() {
        for c in cancellables {
            c.cancel()
        }
    }
}
