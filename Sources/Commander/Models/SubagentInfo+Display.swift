import Foundation

public extension SubagentInfo {
    var id: String {
        agentID
    }

    /// Display label: description if available, otherwise subagentType, otherwise agentID.
    var displayName: String {
        if !description.isEmpty {
            return description
        }
        if !subagentType.isEmpty {
            return subagentType
        }
        return agentID
    }
}
