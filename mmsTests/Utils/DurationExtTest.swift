import Cuckoo
import Foundation
@testable import mms
import Testing

struct DurationExtTest {
    @Test("Now plus 10 second. minus now . should return 10 second")
    func dateSecondIsReturn() throws {
        var now = Date()
        let future = now.addingTimeInterval(-10).toInstant()
        let time = Int(now.timeIntervalSince(future.toDate()).rounded())
        #expect(time == 10)
    }
}
