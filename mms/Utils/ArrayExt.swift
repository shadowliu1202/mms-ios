import Foundation

extension Array {
    //TODO : 特別注意，ForEach會造成一整排一起刷新。
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0 ..< Swift.min($0 + size, count)])
        }
    }
}
