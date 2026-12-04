@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: CodexRolloutStoreTests
 solid-category: unit-test
 solid-description: Verifies rollout discovery, session titles, rollout metadata parsing and rollout event summaries.
 */
@Suite("Codex Rollout Store")
struct CodexRolloutStoreTests {
    private let directories = IsolatedTemporaryDirectoryProvider()

    @Test("Index titles skip empty ids and default missing names")
    func indexTitlesSkipEmptyIDs() throws {
        try withSUT { sut in
            try sut.fixture.writeSessionIndex([#"{"id":"a","thread_name":"Alpha"}"#, #"{"id":"b"}"#, #"{"id":"","thread_name":"x"}"#])

            #expect(sut.makeStore().indexedSessionTitles() == ["a": "Alpha", "b": ""])
        }
    }

    @Test("Missing index has no titles")
    func missingIndexHasNoTitles() throws {
        try withSUT { sut in
            #expect(sut.makeStore().indexedSessionTitles().isEmpty)
        }
    }

    @Test("Rollout URLs are limited to files modified since the date")
    func rolloutURLsAreLimitedByModificationDate() throws {
        try withSUT { sut in
            try sut.fixture.writeRollout(threadID: sut.threadID, lines: ["{}"], modified: sut.epoch)
            let recent = try sut.fixture.writeRollout(threadID: sut.otherThreadID, lines: ["{}"], modified: sut.epoch.addingTimeInterval(100))

            let urls = sut.makeStore().rolloutURLs(modifiedSince: sut.epoch.addingTimeInterval(50))

            #expect(urls.map(\.lastPathComponent) == [recent.lastPathComponent])
        }
    }

    @Test("Rollout URL lookup picks the newest file of the thread")
    func rolloutURLLookupPicksNewestFile() throws {
        try withSUT { sut in
            try sut.fixture.writeRollout(threadID: sut.threadID, lines: ["{}"], modified: sut.epoch, folder: "2025/01/01")
            let newest = try sut.fixture.writeRollout(
                threadID: sut.threadID,
                lines: ["{}"],
                modified: sut.epoch.addingTimeInterval(10),
                folder: "2025/01/02"
            )
            try sut.fixture.writeRollout(threadID: sut.otherThreadID, lines: ["{}"], modified: sut.epoch.addingTimeInterval(99))

            #expect(sut.makeStore().rolloutURL(threadID: sut.threadID)?.canonicalPath == newest.canonicalPath)
            #expect(sut.makeStore().rolloutURL(threadID: "unknown") == nil)
        }
    }

    @Test("Parsed rollout carries metadata, tokens and rate limits")
    func parsedRolloutCarriesMetadata() throws {
        try withSUT { sut in
            try sut.fixture.writeRollout(threadID: sut.threadID, lines: sut.fullRollout)

            let rollout = try #require(sut.makeStore().parsedRollout(threadID: sut.threadID, fallbackTitle: ""))

            #expect(rollout.threadID == sut.threadID)
            #expect(rollout.title == "Rollout title")
            #expect(rollout.cwd == "/work/sub")
            #expect(rollout.model == "gpt-5")
            #expect(rollout.totalTokens == 1_500)
            #expect(rollout.currentContextTokens == 400)
            #expect(rollout.contextWindow == 200_000)
            #expect(rollout.updatedAt == sut.epoch.addingTimeInterval(9))
            #expect(rollout.startedAt == sut.epoch.addingTimeInterval(0.5))
            #expect(rollout.rateLimits?.fiveHour?.usedPercentage == 12.5)
            #expect(rollout.rateLimits?.fiveHour?.resetsAt == 1_800_000_000)
            #expect(rollout.rateLimits?.sevenDay?.usedPercentage == 40)
        }
    }

    @Test("Fallback title wins over the rollout title")
    func fallbackTitleWinsOverRolloutTitle() throws {
        try withSUT { sut in
            try sut.fixture.writeRollout(threadID: sut.threadID, lines: sut.fullRollout)

            let rollout = try #require(sut.makeStore().parsedRollout(threadID: sut.threadID, fallbackTitle: "Indexed"))

            #expect(rollout.title == "Indexed")
        }
    }

    @Test("Rollout without a working directory is not parsed")
    func rolloutWithoutWorkingDirectoryIsNotParsed() throws {
        try withSUT { sut in
            let meta = sut.lines.line(at: "2025-01-01T00:00:01Z", type: "session_meta", payload: #"{"source":"cli"}"#)
            try sut.fixture.writeRollout(threadID: sut.threadID, lines: [meta])

            #expect(sut.makeStore().parsedRollout(threadID: sut.threadID, fallbackTitle: "") == nil)
        }
    }

    @Test("Unknown thread has no parsed rollout")
    func unknownThreadHasNoParsedRollout() throws {
        try withSUT { sut in
            #expect(sut.makeStore().parsedRollout(threadID: sut.threadID, fallbackTitle: "") == nil)
        }
    }

    @Test("Rollout without timestamps uses the file modification date")
    func rolloutWithoutTimestampsUsesFileDate() throws {
        try withSUT { sut in
            let meta = sut.lines.line(at: nil, type: "session_meta", payload: #"{"cwd":"/w"}"#)
            try sut.fixture.writeRollout(threadID: sut.threadID, lines: [meta], modified: sut.epoch)

            let rollout = try #require(sut.makeStore().parsedRollout(threadID: sut.threadID, fallbackTitle: ""))

            #expect(rollout.updatedAt == sut.epoch)
            #expect(rollout.startedAt == sut.epoch)
            #expect(rollout.rateLimits == nil)
            #expect(rollout.model.isEmpty)
        }
    }

    @Test("Rate limits keep only the reported windows and drop empty ones")
    func rateLimitsKeepReportedWindows() throws {
        try withSUT { sut in
            let meta = sut.lines.sessionMeta(at: "2025-01-01T00:00:01Z", cwd: "/w", title: nil, startedAt: "2025-01-01T00:00:00Z")
            let primaryOnly = sut.lines.tokenCount(
                at: "2025-01-01T00:00:02Z",
                total: 1,
                last: 1,
                window: 1,
                rateLimits: sut.lines.rateLimits(primary: 5, secondary: nil)
            )
            try sut.fixture.writeRollout(threadID: sut.threadID, lines: [meta, primaryOnly])
            let emptyLimits = sut.lines.tokenCount(at: "2025-01-01T00:00:02Z", total: 1, last: 1, window: 1, rateLimits: "{}")
            try sut.fixture.writeRollout(threadID: sut.otherThreadID, lines: [meta, emptyLimits])

            let primary = try #require(sut.makeStore().parsedRollout(threadID: sut.threadID, fallbackTitle: ""))
            let empty = try #require(sut.makeStore().parsedRollout(threadID: sut.otherThreadID, fallbackTitle: ""))

            #expect(primary.rateLimits?.fiveHour?.usedPercentage == 5)
            #expect(primary.rateLimits?.sevenDay == nil)
            #expect(empty.rateLimits == nil)
        }
    }

    @Test("Recent rollouts are keyed by thread and use indexed titles")
    func recentRolloutsAreKeyedByThread() throws {
        try withSUT { sut in
            let meta = sut.lines.sessionMeta(at: "2025-01-01T00:00:01Z", cwd: "/w", title: nil, startedAt: "2025-01-01T00:00:00Z")
            try sut.fixture.writeRollout(threadID: sut.threadID, lines: [meta], modified: sut.epoch.addingTimeInterval(1_000))
            try sut.fixture.writeRollout(threadID: sut.otherThreadID, lines: [meta], modified: sut.epoch)

            let rollouts = sut.makeStore().recentParsedRollouts(
                now: sut.epoch.addingTimeInterval(1_010),
                threshold: 100,
                titlesByID: [sut.threadID: "Indexed"]
            )

            #expect(Array(rollouts.keys) == [sut.threadID])
            #expect(rollouts[sut.threadID]?.title == "Indexed")
        }
    }

    @Test("Rollout events are summarized newest first within the limit")
    func rolloutEventsAreSummarizedNewestFirst() throws {
        try withSUT { sut in
            try sut.fixture.writeRollout(threadID: sut.threadID, lines: eventLines(sut))

            let events = sut.makeStore().rolloutEvents(threadID: sut.threadID, limit: 100)

            let tokens = "total \(1_500.formatted(.number.notation(.compactName))) · output \(200.formatted(.number.notation(.compactName)))"
            #expect(events.map(\.kind) == ["foo", "Message", "Response", "Event", "Tokens", "Turn", "Session"])
            #expect(events.map(\.summary) == ["", "assistant", "function_call", "agent_message", tokens, "gpt-5 · /w", "cli · /w"])
            #expect(events.last?.timestamp == sut.epoch.addingTimeInterval(1))
            #expect(Set(events.map(\.id)).count == events.count)
        }
    }

    @Test("Rollout events respect the limit and unknown threads have none")
    func rolloutEventsRespectLimit() throws {
        try withSUT { sut in
            try sut.fixture.writeRollout(threadID: sut.threadID, lines: eventLines(sut))

            #expect(sut.makeStore().rolloutEvents(threadID: sut.threadID, limit: 2).map(\.kind) == ["foo", "Message"])
            #expect(sut.makeStore().rolloutEvents(threadID: sut.otherThreadID, limit: 5).isEmpty)
        }
    }

    private func eventLines(_ sut: CodexRolloutStoreSUT) -> [String] {
        let lines = sut.lines
        let tokenPayload = #"{"type":"token_count","info":{"total_token_usage":{"total_tokens":1500,"output_tokens":200}}}"#
        return [
            lines.line(at: "2025-01-01T00:00:01Z", type: "session_meta", payload: #"{"source":"cli","cwd":"/w"}"#),
            lines.line(at: "2025-01-01T00:00:02Z", type: "turn_context", payload: #"{"model":"gpt-5","cwd":"/w"}"#),
            lines.line(at: "2025-01-01T00:00:03Z", type: "event_msg", payload: tokenPayload),
            lines.line(at: "2025-01-01T00:00:04Z", type: "event_msg", payload: #"{"type":"agent_message"}"#),
            lines.line(at: "2025-01-01T00:00:05Z", type: "response_item", payload: #"{"type":"function_call"}"#),
            lines.line(at: "2025-01-01T00:00:06Z", type: "message", payload: #"{"role":"assistant"}"#),
            lines.line(at: "2025-01-01T00:00:07Z", type: "foo", payload: "{}")
        ]
    }

    private func withSUT(_ body: (CodexRolloutStoreSUT) throws -> Void) throws {
        try directories.withDirectory { root in
            try body(CodexRolloutStoreSUT(fixture: CodexHomeFixture(root: root)))
        }
    }
}
