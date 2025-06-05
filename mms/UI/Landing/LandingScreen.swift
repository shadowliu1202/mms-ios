import SwiftUI

struct LandingScreen: View {
    @Environment(\.scenePhase) var scenePhase

    var body: some View {
        LoginScreen()
            .registerDestination()
            .resetPasswordDestination()
    }
}
