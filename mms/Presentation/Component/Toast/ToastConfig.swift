import SwiftUI

struct ToastConfig: Identifiable {
    enum `Type` {
        case info, error, warning, success, general
    }

    enum Duration {
        case short, long

        var seconds: Double {
            switch self {
            case .short: 2
            case .long: 3.5
            }
        }
    }

    enum Position {
        case top(adaptForDynamicIsland: Bool)
        case center
    }

    let id = UUID()

    let image: ImageResource
    let title: LocalizedStringKey?
    let content: LocalizedStringKey
    let type: Type
    let position: Position
    let duration: Duration
    let closeOnGesture: Bool

    init(
        image: ImageResource,
        title: LocalizedStringKey? = nil,
        content: LocalizedStringKey,
        type: Type,
        position: Position,
        duration: Duration = .long,
        closeOnGesture: Bool = true
    ) {
        self.image = image
        self.title = title
        self.content = content
        self.type = type
        self.position = position
        self.duration = duration
        self.closeOnGesture = closeOnGesture
    }
}
