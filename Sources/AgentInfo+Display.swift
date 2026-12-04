import Foundation

public extension AgentInfo {
    var id: Int {
        pid
    }

    var displayName: String {
        agentName.isEmpty ? model : agentName
    }

    var shortDir: String {
        let components = workingDir.split(separator: "/", omittingEmptySubsequences: true)
        if let last = components.last {
            return String(last)
        }
        return workingDir.hasPrefix("/") ? "/" : ""
    }

    var updatedAtDate: Date {
        Date(timeIntervalSince1970: updatedAt)
    }

    /// The projects directory for this agent's account.
    var projectsDir: URL {
        URL(fileURLWithPath: claudeDir).appendingPathComponent("projects")
    }
}
