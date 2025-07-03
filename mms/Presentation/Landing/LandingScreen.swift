import SwiftUI

struct LandingScreen: View {
    @Environment(\.scenePhase) var scenePhase
    @Environment(\.showToast) var showToast
    @State var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            LoginScreen()
                .registerDestination()
                .resetPasswordDestination()
                .registerPortalMaintenanceDestination()
                .registerOtpLogin()
                .errorDestination()
                .termsDestination()
                .onHandleError { error in
                    showToast(.init(
                        text: "\(error.localizedDescription)",
                        type: .error
                    ))
                }
        }
        .onNavigator(
            { path.append($0) },
            { path.removeLast(path.count) }
        )
    }
}
