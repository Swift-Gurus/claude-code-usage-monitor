import SwiftUI

extension ToolData {
    /// Chip color used in the log viewer, grouped by tool family.
    var chipColor: Color {
        switch self {
        case .bash:
            .orange

        case .edit, .write:
            .green

        case .read, .grep, .glob:
            .blue

        case .agent:
            .purple

        case .taskCreate, .taskUpdate, .todoWrite:
            .mint

        case .skill, .webSearch, .webFetch:
            .indigo

        case .askUserQuestion, .exitPlanMode:
            .pink

        case .hook:
            .orange

        case .mcp:
            .cyan

        case .other:
            .secondary
        }
    }
}
