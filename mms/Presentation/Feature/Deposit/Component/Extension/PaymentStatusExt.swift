import shared
import SwiftUI

extension PaymentStatus: FilterableItem {
    var labelKey: LocalizedStringKey {
        switch self {
        case .succeeded:
            "common_success"
        case .failed:
            "common_reject"
        case .canceled:
            "common_canceled"
        case .processing:
            "common_pending"
        case .documentRequired:
            "common_floating_2"
        }
    }

    var iconResource: ImageResource {
        switch self {
        case .succeeded:
            .Status.succeeded
        case .failed:
            .Status.failed
        case .canceled:
            .Status.canceled
        case .processing:
            .Status.processing
        case .documentRequired:
            .Status.pending
        }
    }

    func style() -> some ShapeStyle {
        switch self {
        case .succeeded:
            Color.themeColor(for: .statusSuccess)
        case .failed:
            Color.themeColor(for: .statusFailed)
        case .canceled:
            Color.themeColor(for: .statusGeneral)
        case .processing:
            Color.themeColor(for: .statusInfo)
        case .documentRequired:
            Color.themeColor(for: .statusWarning)
        }
    }
}
