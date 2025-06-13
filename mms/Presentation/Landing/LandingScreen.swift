import SwiftUI

struct LandingScreen: View {
    @Environment(\.scenePhase) var scenePhase
    @Environment(\.showToast) var showToast

    var body: some View {
        LoginScreen()
            .registerDestination()
            .resetPasswordDestination()
            .registerPortalMaintenanceDestination()
            .onHandleError { error in
                showToast(toastItem: .init(
                    text: "\(error.localizedDescription)",
                    type: .error
                ))
            }
    }
}
