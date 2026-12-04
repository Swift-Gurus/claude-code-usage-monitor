import SwiftUI

public enum LogRole {
    case assistant
    case system
    case user

    /// Indicator-dot color used in the log viewer's message headers.
    var dotColor: Color {
        switch self {
        case .user:
            .green

        case .assistant:
            .blue

        case .system:
            .orange
        }
    }
}
