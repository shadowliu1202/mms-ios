import Combine
import Foundation
import SwiftUICore
import Theming
import ViewInspector

final class Inspection<V>: InspectionEmissary {
    let notice = PassthroughSubject<UInt, Never>()
    var callbacks: [UInt: (V) -> Void] = [:]
    func visit(_ view: V, _ line: UInt) {
        if let callback = callbacks.removeValue(forKey: line) {
            callback(view)
        }
    }
}

public let TEST_WRAPPED_ID: String = "wrapped"

struct TestWrapperView<Wrapped: View>: View {
    @State var myThemeManager: ThemeManager = .init(initialTheme: .default)
    let inspection = Inspection<Self>()
    var wrapped: Wrapped

    init(wrapped: Wrapped) {
        self.wrapped = wrapped
    }

    var body: some View {
        wrapped
            .id(TEST_WRAPPED_ID)
            .onReceive(inspection.notice) {
                self.inspection.visit(self, $0)
            }
            .environment(myThemeManager)
            .environment(\.theme, myThemeManager.selectedTheme)
    }
}
