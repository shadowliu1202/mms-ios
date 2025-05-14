import SwiftUI

struct NavigationMenu: View {
    @Binding var isShowing: Bool
    var content: AnyView
    var edgeTransition: AnyTransition = .move(edge: .leading)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            if (isShowing) {
                Color.black
                    .opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        isShowing.toggle()
                    }
                content
                    .transition(edgeTransition)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.2), value: isShowing)
    }
}


struct DrawerView: View {
    @EnvironmentObject var vm: MmsViewModel
    @Binding var selectedNavigationItem: Int
    @Binding var isDrawerOpen: Bool
    
    var body: some View {
        HStack {
            ZStack {
                Rectangle()
                    .fill(.white)
                    .frame(width: 270)
                    .shadow(color: .green.opacity(0.1), radius: 5, x: 0, y: 3)
                
                VStack(alignment: .leading) {
                    ForEach(NavigationDrawerRowType.allCases, id: \.self) { row in
                        RowView(isSelected: selectedNavigationItem == row.rawValue, imageName: row.iconName, title: row.title) {
                            selectedNavigationItem = row.rawValue
                            isDrawerOpen.toggle()
                        }
                    }
                    Button("Logout") {
                        Task{
                            await vm.logout()
                        }
                    }
                    .padding()
                    .buttonStyle(.bordered)
                    Spacer()
            
                }
                .padding(.top, 100)
                .frame(width: 270)
            }
            Spacer()
        }
    }
}

func RowView(isSelected: Bool, imageName: String, title: String, action: @escaping () -> Void) -> some View {
    Button {
        action()
    } label: {
        HStack(spacing: 20) {
            Rectangle()
                .fill(isSelected ? .green : .white)
                .frame(width: 5)
            Image(imageName)
                .resizable()
                .renderingMode(.template)
                .foregroundColor(isSelected ? .black : .gray)
                .frame(width: 26, height: 26)
            Text(title)
                .font(.system(size: 14, weight: .regular))
            Spacer()
        }
    }
    .frame(height: 50)
    .background(isSelected ? .green.opacity(0.5) : .white)
}
