import Factory
import shared
import SwiftUI

@main
struct MmsApp: App {
    @StateObject var mmsViewModel = MmsViewModel()
    @Injected(\.networkConfig) var networkConfig
    init() {
        doInitKoin(networkConfig: networkConfig)
    }

    let module: BrandModule = .init()
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ContentView()
            }
            .environmentObject(mmsViewModel)
        }
    }
}
