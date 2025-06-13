import SwiftUI

extension View {
    func registerPortalMaintenanceDestination() -> some View {
        navigationDestination(for: PortalMaintenanceScreen.Destination.self) { _ in
            PortalMaintenanceScreen()
                .navigationBarBackButtonHidden(true)
        }
    }
}

struct PortalMaintenanceScreen: View {
    struct Destination: Hashable {}
    var body: some View {
        Text("Portal Maintenance Screen")
    }
}
