import Foundation

enum AccountSelection : CaseIterable, Identifiable{
    var id: Self { self }
    case mobile, email
}
