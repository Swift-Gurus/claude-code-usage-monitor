import Foundation

/**
 solid-name: DesktopAppScanner
 solid-category: service
 solid-description: Discovers the active Claude desktop app sessions. Sessions are listed only while the app is running and only when they
   are not archived and have a project transcript.
 */
struct DesktopAppScanner: DesktopSessionScanning {
    private let app: ClaudeAppRunningChecking
    private let locator: DesktopSessionFileLocating
    private let reader: JSONObjectFileReading
    private let mapper: DesktopSessionMapping
    private let transcripts: DesktopSessionTranscriptChecking

    init(
        app: ClaudeAppRunningChecking,
        locator: DesktopSessionFileLocating,
        reader: JSONObjectFileReading,
        mapper: DesktopSessionMapping,
        transcripts: DesktopSessionTranscriptChecking
    ) {
        self.app = app
        self.locator = locator
        self.reader = reader
        self.mapper = mapper
        self.transcripts = transcripts
    }

    /// Scan for active desktop app sessions.
    /// Shows all non-archived sessions that have a JSONL file, as long as Claude.app is running.
    func findActiveSessions() -> [DesktopSession] {
        // 1. searching active session, if the algorythm changes, we must change
        guard app.isClaudeAppRunning() else {
            return []
        }
        return locator.sessionFiles()
            .compactMap { reader.readObject(at: $0).flatMap { mapper.makeSession(from: $0.fields) } }
            .filter(transcripts.hasTranscript)
    }
}
