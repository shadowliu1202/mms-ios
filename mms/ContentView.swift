import Factory
import KMPNativeCoroutinesAsync
import SwiftUI

struct ContentView: View {
    @StateObject private var testModel = TestModel()
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")

            Button("Test") {
                testModel.test()
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}

class TestModel: ObservableObject {
    @Injected(\.portalAppService) private var portalService

    func test() {
        Task {
            let result = try await asyncFunction(for: portalService.getPortalStatus())
            print("result: \(result)")
        }
    }
}
