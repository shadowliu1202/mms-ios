import Combine
import Factory
import shared
import SwiftUI

extension View {
    func bindOutOfServiceManager() -> some View {
        modifier(OutOfServiceManager())
    }
}

private struct OutOfServiceManager: ViewModifier {
    @StateObject var service: OutOfService = .init()
    @Environment(\.scenePhase) var scenePhase

    func body(content: Content) -> some View {
        content
            .onChange(of: scenePhase, initial: true) { _, newPhase in
                if newPhase == .active {
                    service.checkPortal()
                }
            }
            .fullScreenCover(item: $service.serviceError) { error in
                switch error {
                case .restrictedArea:
                    RestrictedAreaScreen()
                case .maintenance(let duration):
                    PortalMaintenanceScreen(maintainSecond: Int(duration.components.seconds))
                }
            }
            .environmentObject(service)
    }
}

@MainActor
class OutOfService: ComposeObservableObject<AnyObject> {
    enum Error: Identifiable {
        case restrictedArea, maintenance(Duration)
        var id: String {
            switch self {
            case .restrictedArea:
                return "restrictedArea"
            case .maintenance(let duration):
                return "maintenance_\(duration)" // Assuming Duration is String-representable
            }
        }
    }

    @ObservationIgnored @Injected(\.portalAdapter) private var portalAdapter

    @Published var serviceError: Error? = nil

    func checkPortal() {
        Task {
            do {
                let status = try await portalAdapter.getPortalStatus()
                switch onEnum(of: status) {
                case .allPortal(let until):
                    guard let leftSecond = until.leftSecond else { return }
                    serviceError = .maintenance(.seconds(leftSecond.doubleValue))
                case .product:
                    serviceError = nil
                }
            } catch is RestrictedException {
                serviceError = .restrictedArea
            } catch {
                publisher = .error(error)
            }
        }
    }

    func backToNormal() {
        serviceError = nil
    }
}
