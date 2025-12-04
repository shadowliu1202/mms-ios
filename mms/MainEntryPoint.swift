import Foundation
import SwiftUI

@main
struct MainEntryPoint {
    static func main() {
        if isTesting() {
            TestApp.main()
        } else {
            MmsApp.main()
        }
    }

    private static func isTesting() -> Bool {
        NSClassFromString("XCTestCase") != nil
    }
}

private struct TestApp: App {
    var body: some Scene {
        WindowGroup {
            Text(verbatim: "testing")
        }
    }
}
