import Foundation
import SwiftUI

enum PublishEvent<T>: Equatable {
    static func == (_: PublishEvent, _: PublishEvent) -> Bool {
        return false
    }

    case error(Error)
    case event(T)
}

@MainActor
protocol EventConsumer {
    associatedtype CustomEvent
    var publisher: PublishEvent<CustomEvent>? { get }
    func consumed()
}

@Observable
class EventPublisher<T> : EventConsumer {
    var publisher: PublishEvent<T>? = nil
    func consumed() {
        publisher = nil
    }
}

class ComposeObservableObject<T>: ObservableObject, EventConsumer {
    @Published var publisher: PublishEvent<T>? = nil
    func consumed() {
        publisher = nil
    }
}

extension View {
    func onConsume<Consumer: EventConsumer>(_ consumer: Consumer, _ errorHandler: HandleError = HandleError { _ in }, _ consume: @escaping (Consumer.CustomEvent) -> Void = { _ in }) -> some View {
        return onChange(of: consumer.publisher) { _,newValue in
            switch newValue {
            case let .error(err):
                errorHandler(error: err)
            case .none:
                break
            case let .some(.event(customEvent)):
                consume(customEvent)
            }
            consumer.consumed()
        }
    }
}
