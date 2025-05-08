import Factory
import shared
import SwiftUI

@main
struct MmsApp: App {
    @Injected(\.networkConfig) var networkConfig
    init() {
        doInitKoin(networkConfig: networkConfig)
    }

    let module: BrandModule = .init()
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
