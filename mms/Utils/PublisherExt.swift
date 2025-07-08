import Combine
import Foundation

func getFirstValue<T: Publisher>(_ publisher: T) async -> T.Output? where T.Failure == Never {
    for await value in publisher.values {
        return value  // 回傳第一筆就結束
    }
    return nil
}


extension Publisher {
    func firstOrThrow() async throws -> Output {
        for try await value in self.values {
            return value
        }
        throw NSError(domain: "", code: 0)
    }
}
