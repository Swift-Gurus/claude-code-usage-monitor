@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: DesktopAppScannerSUT
 solid-category: test-fixture
 solid-description: Prepares a desktop session scanner over a temporary sessions folder, with a stubbed running app check and a stubbed set of
   sessions that have transcripts.
 */
struct DesktopAppScannerSUT {
    let root: URL

    init() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("DesktopSessions-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    func writeSession(named name: String, fields: [String: Any]) throws {
        let directory = root.appendingPathComponent("tab/project")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try JSONSerialization.data(withJSONObject: fields).write(to: directory.appendingPathComponent("\(name).json"))
    }

    func makeScanner(appRunning: Bool, sessionsWithTranscript: Set<String>) -> DesktopAppScanner {
        DesktopAppScanner(
            app: ClaudeAppRunningCheckerStub(isRunning: appRunning),
            locator: DesktopSessionFileLocator(fileSystem: FileManager.default, sessionsDirectory: root),
            reader: JSONObjectFileReader(),
            mapper: DesktopSessionFieldMapper(),
            transcripts: DesktopSessionTranscriptCheckerStub(sessionIDs: sessionsWithTranscript)
        )
    }

    func remove() {
        try? FileManager.default.removeItem(at: root)
    }
}
