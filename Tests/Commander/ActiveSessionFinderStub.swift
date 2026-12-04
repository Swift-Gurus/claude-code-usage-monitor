@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: ActiveSessionFinderStub
 solid-category: test-fixture
 solid-description: Returns a fixed list of active sessions in place of process scanning.
 */
struct ActiveSessionFinderStub: SessionFinding {
    let sessions: [ActiveSession]

    func findActiveSessions(projectsDir _: URL?) -> [ActiveSession] {
        sessions
    }
}
