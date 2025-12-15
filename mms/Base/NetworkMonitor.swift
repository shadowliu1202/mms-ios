import Combine
import Foundation
import Network
import SwiftUICore

@Observable
class NetworkMonitor {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    private var cancellables = Set<AnyCancellable>()

    private(set) var isConnected: Bool = true

    init() {
        monitor.pathUpdateHandler = { [unowned self] path in
            isConnected = path.status == .satisfied
        }
        monitor.start(queue: queue)
    }
}

extension View {
    func taskOnConnect(_ action: @escaping @Sendable () async -> Void) -> some View {
        modifier(TaskOnConnectModifier(action: action))
    }
}


struct TaskOnConnectModifier : ViewModifier {
    @Environment(NetworkMonitor.self) var networkMonitor: NetworkMonitor
    let action: () async -> Void
    
    func body(content: Content) -> some View {
        content.task(id: networkMonitor.isConnected) {
            if networkMonitor.isConnected {
                await action()
            }
        }
    }
}
