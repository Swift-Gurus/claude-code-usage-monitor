@testable import ClaudeUsageBarLib

/**
 solid-name: DesktopSessionTranscriptCheckerStub
 solid-category: test-double
 solid-description: Reports a transcript only for a fixed set of cli session ids.
 */
struct DesktopSessionTranscriptCheckerStub: DesktopSessionTranscriptChecking {
    let sessionIDs: Set<String>

    func hasTranscript(for session: DesktopSession) -> Bool {
        sessionIDs.contains(session.cliSessionID)
    }
}
