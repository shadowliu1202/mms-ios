import Foundation
import shared
import SwiftUI

struct LandingHomeScreen: View {
    @Binding var isDrawerOpen: Bool
    @Environment(\.navigator) var navigator
    @Environment(MmsViewModel.self) var vm

    @State var isCollapsed: Bool = false
    var body: some View {
        ScrollView {
            LazyVStack {
                Image(.SBK)
                    .resizable()
                    .scaledToFill()
                    .clipped()
                    .overlay {
                        GeometryReader { proxy in
                            Color.clear.onChange(of: proxy.frame(in: .global)) {
                                if proxy.frame(in: .global).minY + proxy.size.height < 0 {
                                    isCollapsed = true
                                } else {
                                    isCollapsed = false
                                }
                            }
                        }
                    }

                Text("Landing Home Screen")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                Button("Register") { navigator.append(RegisterStep1View.Destination()) }

                ForEach(0 ..< 100, id: \.self) { index in
                    Text("item \(index)")
                }
            }
        }
        .menuTopBar(title: "landing home", isDrawerOpen: $isDrawerOpen) {
            Group {
                if isCollapsed {
                    Text("test")
                }
            }
        }
    }
}
