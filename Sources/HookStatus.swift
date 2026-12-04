import SwiftUI

public enum HookStatus {
    case blockingError
    case cancelled
    case progress
    case success
    case systemMessage

    /// Short badge label, or nil for statuses that don't show a badge (systemMessage).
    var badgeLabel: String? {
        switch self {
        case .progress:
            "STARTED"

        case .success:
            "DONE"

        case .blockingError:
            "BLOCKED"

        case .cancelled:
            "CANCELLED"

        case .systemMessage:
            "SYSTEM"
        }
    }

    /// Badge tint color used in hook detail views.
    var badgeColor: Color {
        switch self {
        case .blockingError:
            .red

        case .cancelled:
            .gray

        case .progress:
            .secondary

        case .success, .systemMessage:
            .orange
        }
    }
}
