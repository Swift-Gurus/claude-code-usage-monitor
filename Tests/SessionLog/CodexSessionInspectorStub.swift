@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CodexSessionInspectorStub
 solid-category: test-double
 solid-description: Supplies a fixed Codex session for any thread id and exposes the Codex home it was created for.
 */
struct CodexSessionInspectorStub: CodexSessionInspecting {
    let homePath: String
    let storedSession: CodexSession?
    let acceptedNow: Date

    func findActiveSessions(now _: Date) -> [CodexSession] {
        []
    }

    func session(threadID _: String, now: Date) -> CodexSession? {
        now == acceptedNow ? storedSession : nil
    }

    func childSessions(parentThreadID _: String, now _: Date) -> [CodexSession] {
        []
    }

    func rolloutEvents(threadID _: String, limit _: Int) -> [CodexRolloutEvent] {
        []
    }

    func rolloutURL(threadID _: String) -> URL? {
        nil
    }
}
