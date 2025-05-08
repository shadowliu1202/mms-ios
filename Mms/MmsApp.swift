import shared
import SwiftUI

@main
struct MmsApp: App {
    init() {
        doInitKoin(networkConfig: NetworkConfigImpl())
    }

    let module: BrandModule = .init()
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

final class NetworkConfigImpl: NetworkConfig {
    var debug: Bool = true

    var downloadHost: String = ""

    var host: String = ""
}
