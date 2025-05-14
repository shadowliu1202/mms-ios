import SwiftUI

struct LandingScreen : View {
    @EnvironmentObject var vm: MmsViewModel
    @Environment(\.scenePhase) var scenePhase
    @State var path = NavigationPath()
    
    @StateObject private var testModel = TestModel()
    var body: some View {
        NavigationStack(path: $path) {
            VStack {
                Image(systemName: "globe")
                    .imageScale(.large)
                    .foregroundStyle(.tint)
                Text("Hello, world!")
                Button("Test") {
                    Task{
                        await vm.login()
                    }
                }
                NavigationLink(value: RegisterRoute(), label: {
                    Text("Register")
                        .padding(.horizontal, 8)
                        .padding(.vertical, 12)
                        .foregroundStyle(.gray)
                })
            }
            .registerDestination()
            .padding()
            .frame(minWidth:0, maxWidth: .infinity, minHeight: 0, maxHeight:.infinity)
            .background(Color.green)
        }
    }
}

