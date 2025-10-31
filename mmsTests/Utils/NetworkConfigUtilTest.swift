import Cuckoo
import Foundation
@testable import mms
import Testing

private let candidateA = "https://www.baidu.com/"
private let candidateB = "https://www.google.com/"
private let candidateC = "https://www.instagram.com/"

//@Suite(.container)
struct NetworkConfigUtilTest {
    private let hosts: [String] = [candidateA, candidateB, candidateC]

    @Test("When A,B,C hosts are reachable and C is the fastest, return C")
    func returnFastestSuccess() throws {
        let mockSession = MockURLSessionProtocol()
        stub(mockSession) { stub in
            when(stub.data(for: any())).then { request in
                switch request.url?.absoluteString {
                case candidateA:
                    sleep(3)
                case candidateB:
                    sleep(2)
                case candidateC:
                    sleep(1)
                default:
                    fatalError()
                }
                return createResponse(by: 200)
            }
        }

        let actual = NetworkConfigUtil(portalHosts: hosts, updateHosts: hosts, urlSession: mockSession).checkHosts()

        #expect(candidateC == actual.portalHost)
        #expect(candidateC == actual.updateHost)
    }

    @Test("When C is unreachable and A,B are reachable and B is the fastest, return B")
    func returnFastestSuccess2() throws {
        let mockSession = MockURLSessionProtocol()
        stub(mockSession) { stub in
            when(stub.data(for: any())).then { request in
                switch request.url?.absoluteString {
                case candidateA:
                    sleep(3)
                    return createResponse(by: 200)
                case candidateB:
                    sleep(2)
                    return createResponse(by: 200)
                case candidateC:
                    return createResponse(by: 404)
                default:
                    fatalError()
                }
            }
        }

        let actual = NetworkConfigUtil(portalHosts: hosts, updateHosts: hosts, urlSession: mockSession).checkHosts()

        #expect(candidateB == actual.portalHost)
        #expect(candidateB == actual.updateHost)
    }

    @Test("When A,B,C are reachable and A return in 7s, B return in 6s, C return in 5s, return default A")
    func timeoutDefault() throws {
        let mockSession = MockURLSessionProtocol()
        stub(mockSession) { stub in
            when(stub.data(for: any())).then { request in
                switch request.url?.absoluteString {
                case candidateA:
                    sleep(7)
                    return createResponse(by: 200)
                case candidateB:
                    sleep(6)
                    return createResponse(by: 200)
                case candidateC:
                    sleep(5)
                    return createResponse(by: 200)
                default:
                    fatalError()
                }
            }
        }

        let actual = NetworkConfigUtil(portalHosts: hosts, updateHosts: hosts, urlSession: mockSession).checkHosts()

        #expect(candidateA == actual.portalHost)
        #expect(candidateA == actual.updateHost)
    }

    @Test(
        "Given portal hosts A,B, update hosts B,C, When A,B,C are reachable and A return in 7s, B return in 6s, C return in 1s, return portal host A, update host C"
    )
    func timeoutDefault2() throws {
        let mockSession = MockURLSessionProtocol()
        stub(mockSession) { stub in
            when(stub.data(for: any())).then { request in
                switch request.url?.absoluteString {
                case candidateA:
                    sleep(7)
                    return createResponse(by: 200)
                case candidateB:
                    sleep(6)
                    return createResponse(by: 200)
                case candidateC:
                    sleep(1)
                    return createResponse(by: 200)
                default:
                    fatalError()
                }
            }
        }

        let actual = NetworkConfigUtil(
            portalHosts: [candidateA, candidateB],
            updateHosts: [candidateB, candidateC],
            urlSession: mockSession
        ).checkHosts()

        #expect(candidateA == actual.portalHost)
        #expect(candidateC == actual.updateHost)
    }

    @Test("When A,B,C is unreachable, return default A")
    func errorDefault() throws {
        let mockSession = MockURLSessionProtocol()
        stub(mockSession) { stub in
            when(stub.data(for: any())).then { _ in
                createResponse(by: 404)
            }
        }

        let actual = NetworkConfigUtil(portalHosts: hosts, updateHosts: hosts, urlSession: mockSession).checkHosts()

        #expect(candidateA == actual.portalHost)
        #expect(candidateA == actual.updateHost)
    }

    @Test(
        "Given portal hosts A,B, update hosts B,C, When A,B are unreachable, C is reachable and return in 1s, return portal host A, update host C"
    )
    func errorDefault2() throws {
        let mockSession = MockURLSessionProtocol()
        stub(mockSession) { stub in
            when(stub.data(for: any())).then { request in
                switch request.url?.absoluteString {
                case candidateA:
                    return createResponse(by: 404)
                case candidateB:
                    return createResponse(by: 404)
                case candidateC:
                    sleep(1)
                    return createResponse(by: 200)
                default:
                    fatalError()
                }
            }
        }

        let actual = NetworkConfigUtil(
            portalHosts: [candidateA, candidateB],
            updateHosts: [candidateB, candidateC],
            urlSession: mockSession
        ).checkHosts()

        #expect(candidateA == actual.portalHost)
        #expect(candidateC == actual.updateHost)
    }

    private func createResponse(by statusCode: Int) -> (Data, URLResponse) {
        (Data(), HTTPURLResponse(url: URL(string: "https://")!, statusCode: statusCode, httpVersion: nil, headerFields: [:])!)
    }
}
