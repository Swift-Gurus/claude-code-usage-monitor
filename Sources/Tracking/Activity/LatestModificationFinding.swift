import Foundation

/**
 solid-name: LatestModificationFinding
 solid-category: abstraction
 solid-description: Contract for finding the most recent modification time among the files of subagent folders and among the other
   transcripts of a project folder.
 */
protocol LatestModificationFinding {
    func latestModification(inDirectories directories: [URL]) -> Date?
    func latestTranscriptModification(in projectDir: URL, excludingSessionID sessionID: String) -> Date?
}
