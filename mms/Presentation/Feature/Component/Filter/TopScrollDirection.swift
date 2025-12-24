import SwiftUI

extension FilterDatePickerView {
    enum TopScrollDirection {
        case next
        case previous

        var insertionEdge: Edge {
            self == .next ? .trailing : .leading
        }

        var removalEdge: Edge {
            self == .next ? .leading : .trailing
        }
    }
}
