import shared
import SwiftUI

extension DepositMethod {
    var onlineBankImage: ImageResource {
        switch id {
        case "bc360a42-cd16-4fac-add6-5d8cddb52dfd": .OnlineBank.gCash
        case "2cd62b0c-db59-4f37-b518-1d249f53e684": .OnlineBank.UBP
        case "9aa1bc1f-ced7-44ad-9b19-8d0a2fb77f71": .OnlineBank.RCBC
        case "96b46cd1-8fc8-4378-9e99-29d9be59ad11": .OnlineBank.maya
        case "49ebbb41-bb92-4fea-a388-eaf5d1891a52": .OnlineBank.BDO
        default: .OnlineBank.default
        }
    }
}
