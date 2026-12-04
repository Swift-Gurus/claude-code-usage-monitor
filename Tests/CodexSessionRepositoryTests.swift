@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: CodexSessionRepositoryTests
 solid-category: unit-test
 solid-description: Verifies how the Codex session repository merges thread rows with rollout data and lists active sessions.
 */
@Suite("Codex Session Repository")
struct CodexSessionRepositoryTests {
    private let directories = IsolatedTemporaryDirectoryProvider()

    @Test("Session merges the thread row with its rollout")
    func sessionMergesThreadAndRollout() throws {
        try withSUT { sut in
            try sut.fixture.writeRollout(threadID: sut.parentID, lines: sut.rolloutLines)

            let session = try #require(sut.makeRepository().session(threadID: sut.parentID, now: sut.now))

            #expect(session.threadID == sut.parentID)
            #expect(session.title == "Parent")
            #expect(session.cwd == "/rollout")
            #expect(session.model == "gpt-rollout")
            #expect(session.totalTokens == 5_000)
            #expect(session.currentContextTokens == 900)
            #expect(session.contextWindow == 100_000)
            #expect(session.startedAt == sut.epoch.addingTimeInterval(480))
            #expect(session.updatedAt == sut.epoch.addingTimeInterval(540))
        }
    }

    @Test("Indexed titles stand in for a missing rollout title")
    func indexedTitlesStandInForMissingRolloutTitle() throws {
        try withSUT { sut in
            try sut.fixture.writeSessionIndex([#"{"id":"\#(sut.parentID)","thread_name":"Indexed"}"#])
            try sut.fixture.writeRollout(threadID: sut.parentID, lines: sut.rolloutLines)

            let session = try #require(sut.makeRepository().session(threadID: sut.parentID, now: sut.now))

            #expect(session.title == "Indexed")
        }
    }

    @Test("Session without a rollout comes from the thread row")
    func sessionWithoutRolloutComesFromThread() throws {
        try withSUT { sut in
            let session = try #require(sut.makeRepository().session(threadID: sut.parentID, now: sut.now))

            #expect(session.title == "Parent")
            #expect(session.cwd == "/parent")
            #expect(session.model == "gpt-5")
            #expect(session.totalTokens == 20)
            #expect(session.currentContextTokens == 0)
            #expect(session.contextWindow == 0)
            #expect(session.rateLimits == nil)
            #expect(session.updatedAt == sut.now.addingTimeInterval(-60))
            #expect(session.startedAt == sut.now.addingTimeInterval(-160))
        }
    }

    @Test("Session without a thread row comes from the rollout")
    func sessionWithoutThreadComesFromRollout() throws {
        try withSUT { sut in
            try sut.fixture.writeRollout(threadID: sut.rolloutOnlyID, lines: sut.rolloutLines)

            let session = try #require(sut.makeRepository().session(threadID: sut.rolloutOnlyID, now: sut.now))

            #expect(session.cwd == "/rollout")
            #expect(session.totalTokens == 5_000)
            #expect(session.updatedAt == sut.epoch.addingTimeInterval(500))
        }
    }

    @Test("Unknown session is nil")
    func unknownSessionIsNil() throws {
        try withSUT { sut in
            #expect(sut.makeRepository().session(threadID: "nope", now: sut.now) == nil)
        }
    }

    @Test("Child sessions are listed from spawn edges")
    func childSessionsAreListedFromSpawnEdges() throws {
        try withSUT { sut in
            let children = sut.makeRepository().childSessions(parentThreadID: sut.parentID, now: sut.now)

            #expect(children.map(\.threadID) == [sut.childID])
        }
    }

    @Test("Active sessions skip children and stale threads and include recent rollouts")
    func activeSessionsSkipChildrenAndStaleThreads() throws {
        try withSUT { sut in
            try sut.fixture.writeRollout(threadID: sut.rolloutOnlyID, lines: sut.rolloutLines, modified: sut.now.addingTimeInterval(-100))
            try sut.fixture.writeRollout(threadID: sut.staleID, lines: sut.rolloutLines, modified: sut.now.addingTimeInterval(-5_000))

            let sessions = sut.makeRepository().findActiveSessions(now: sut.now)

            #expect(sessions.map(\.threadID) == [sut.parentID, sut.rolloutOnlyID])
        }
    }

    @Test("Repository exposes its home path and rollout URL")
    func repositoryExposesHomePathAndRolloutURL() throws {
        try withSUT { sut in
            let url = try sut.fixture.writeRollout(threadID: sut.parentID, lines: sut.rolloutLines)
            let repository = sut.makeRepository()

            #expect(repository.homePath == sut.fixture.root.path)
            #expect(repository.rolloutURL(threadID: sut.parentID)?.canonicalPath == url.canonicalPath)
            #expect(repository.rolloutEvents(threadID: sut.parentID, limit: 10).count == 3)
        }
    }

    private func withSUT(_ body: (CodexSessionRepositorySUT) throws -> Void) throws {
        try directories.withDirectory { root in
            let sut = CodexSessionRepositorySUT(fixture: CodexHomeFixture(root: root))
            try sut.prepareThreads()
            try body(sut)
        }
    }
}
