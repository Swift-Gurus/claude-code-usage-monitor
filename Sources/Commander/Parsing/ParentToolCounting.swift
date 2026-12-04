import Foundation

/**
 solid-name: ParentToolCounting
 solid-category: abstraction
 solid-description: Contract for counting the tools a parent session called.
 */
protocol ParentToolCounting {
    func parseParentTools(sessionID: String, workingDir: String, projectsDir: URL?) -> [String: Int]
}

/**
 solid-name: ParentToolCountParser
 solid-category: service
 solid-description: Counts tool calls in the parent session's JSONL file. Works for CLI and Commander sessions since they share the same
   JSONL format.
 */
struct ParentToolCountParser: ParentToolCounting {
    private let projects: ClaudeProjectLocating
    private let scanner: TranscriptScanning
    private let trackers: TranscriptTrackerFactory

    init(projects: ClaudeProjectLocating, scanner: TranscriptScanning, trackers: TranscriptTrackerFactory) {
        self.projects = projects
        self.scanner = scanner
        self.trackers = trackers
    }

    func parseParentTools(sessionID: String, workingDir: String, projectsDir: URL?) -> [String: Int] {
        let toolTracker = trackers.makeToolCountTracker()
        let url = projects.transcriptURL(sessionID: sessionID, workingDir: workingDir, projectsDir: projectsDir)
        scanner.scan(at: url, observers: [toolTracker])
        return toolTracker.toolCounts
    }
}
