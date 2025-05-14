import SwiftUI

@MainActor
class MmsViewModel: ObservableObject {
    @Published var isLoggedIn = false
    
    func login() async{
        isLoggedIn = true
    }
    
    func logout() async{
        isLoggedIn = false
    }
}
