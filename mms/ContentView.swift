import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world! : " + EnviromentUtils.appName())
        }
        .padding()
        
    }
}

#Preview {
    ContentView()
}
