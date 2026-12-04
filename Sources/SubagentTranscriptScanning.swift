import Foundation

/**
 solid-name: SubagentTranscriptScanning
 solid-category: abstraction
 solid-description: Contract for finding the subagents of a session by reading its transcript directories.
 */
protocol SubagentTranscriptScanning {
    func scanSubagents(sessionID: String, workingDir: String, projectsDir: URL) -> [SubagentInfo]
}
