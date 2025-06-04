import Foundation

class NetworkConfigUtil {
    private enum HostResult {
        case timeout, valid(String), invalid
    }

    private let timeout: Double
    private let portalHosts: [String]
    private let updateHosts: [String]
    private let urlSession: URLSessionProtocol

    init(
        portalHosts: [String],
        updateHosts: [String],
        timeout: Double = 4,
        urlSession: URLSessionProtocol = URLSession.shared
    ) {
        self.portalHosts = portalHosts
        self.updateHosts = updateHosts
        self.timeout = timeout
        self.urlSession = urlSession
    }

    func checkHosts() -> ConnectionCandidate {
        var result: ConnectionCandidate?
        let semaphore = DispatchSemaphore(value: 0)

        Task {
            result = await self.checkHosts()
            semaphore.signal()
        }

        semaphore.wait()
        return result!
    }

    private func checkHosts() async -> ConnectionCandidate {
        async let portal = findFastestHost(from: portalHosts, fallback: portalHosts.first!)
        async let update = findFastestHost(from: updateHosts, fallback: updateHosts.first!)

        return await ConnectionCandidate(portalHost: portal, updateHost: update)
    }

    private func findFastestHost(from allHosts: [String], fallback defaultHost:String) async -> String {
        return await withTaskGroup(of: HostResult.self) { group in
            group.addTask { [unowned self] in
                try? await Task.sleep(for: .seconds(timeout))
                return .timeout
            }

            for host in allHosts {
                group.addTask {
                    if let result = await self.request(for: host) {
                        .valid(result)
                    } else {
                        .invalid
                    }
                }
            }
            
            var invalidCount = 0
            for await result in group {
                switch result {
                case .timeout:
                    group.cancelAll()
                    return defaultHost
                case let .valid(host):
                    group.cancelAll()
                    return host
                case .invalid:
                    invalidCount += 1
                    if invalidCount == allHosts.count {
                        group.cancelAll()
                        return defaultHost
                    }
                }
            }

            return defaultHost
        }
    }

    private func request(for host: String) async -> String? {
        do {
            try Task.checkCancellation()

            guard let url = URL(string: host) else { return nil }
            var request = URLRequest(url: url)
            request.httpMethod = "HEAD"

            let (_, response) = try await urlSession.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                return nil
            }
            return host
        } catch {
            return nil
        }
    }
}

struct ConnectionCandidate {
    let portalHost: String
    let updateHost: String
}

protocol URLSessionProtocol {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}
