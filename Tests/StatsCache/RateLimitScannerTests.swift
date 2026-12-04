@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Rate limit scanner")
struct RateLimitScannerTests {
    private let provider = ClaudeDirectoryProvider()
    private let loader = RateLimitEventLoaderFactory().makeLoader()

    private func line(_ timestamp: String, _ text: String) -> String {
        RateLimitTranscriptLine(timestamp: timestamp, text: text).json
    }

    @Test("Latest event of a transcript wins, with its reset parsed in the message time zone")
    func latestEventInTranscript() throws {
        try provider.withFixture { fixture in
            try fixture.writeTranscript(project: "p1", session: "sess-1", lines: [
                #"{"type":"user"}"#,
                line("2026-03-15T10:00:00.000Z", "hit limit resets 3pm (America/Toronto)"),
                line("2026-03-15T18:30:00.000Z", "hit limit resets 9:30am (America/Toronto)")
            ])
            try fixture.writeTranscript(project: "p2", session: "sess-2", lines: [
                line("2026-03-14T01:00:00.000Z", "old resets 3pm (America/Toronto)")
            ])

            let event = try #require(loader.lastEvent(claudeDir: fixture.root.path))

            #expect(event.sessionID == "sess-1")
            #expect(event.timestamp.timeIntervalSince1970 == 1_773_599_400)
            #expect(event.message == "hit limit resets 9:30am (America/Toronto)")
            #expect(event.resetsAt == 1_773_667_800)
        }
    }

    @Test("Newest event across transcripts wins")
    func newestAcrossTranscripts() throws {
        try provider.withFixture { fixture in
            try fixture.writeTranscript(project: "p1", session: "sess-1", lines: [
                line("2026-03-15T10:00:00.000Z", "x resets 3pm (America/Toronto)")
            ])
            try fixture.writeTranscript(project: "p2", session: "sess-2", lines: [
                line("2026-03-16T01:00:00.000Z", "y resets 15:00 (Asia/Tokyo)")
            ])

            let event = try #require(loader.lastEvent(claudeDir: fixture.root.path))

            #expect(event.sessionID == "sess-2")
            #expect(event.resetsAt == 1_773_640_800)
        }
    }

    @Test("Reset time after the event stays on the event day")
    func resetLaterSameDay() throws {
        try provider.withFixture { fixture in
            try fixture.writeTranscript(project: "p1", session: "s", lines: [
                line("2026-03-15T10:00:00.000Z", "z resets 3:30pm (UTC)")
            ])

            let event = try #require(loader.lastEvent(claudeDir: fixture.root.path))

            #expect(event.resetsAt == 1_773_588_600)
        }
    }

    @Test("Reset time before the event rolls over to the next day")
    func resetRollsToNextDay() throws {
        try provider.withFixture { fixture in
            try fixture.writeTranscript(project: "p1", session: "s", lines: [
                line("2026-03-15T16:00:00.000Z", "z resets 3:30pm (UTC)")
            ])

            let event = try #require(loader.lastEvent(claudeDir: fixture.root.path))

            #expect(event.resetsAt == 1_773_675_000)
        }
    }

    @Test("Messages without a parsable reset time have no reset")
    func unparsableReset() throws {
        try provider.withFixture { fixture in
            try fixture.writeTranscript(project: "p1", session: "s", lines: [
                line("2026-03-15T10:00:00.000Z", "limit reached")
            ])
            try fixture.writeTranscript(project: "p2", session: "t", lines: [
                line("2026-03-14T10:00:00.000Z", "resets soon (UTC)")
            ])

            let event = try #require(loader.lastEvent(claudeDir: fixture.root.path))

            #expect(event.sessionID == "s")
            #expect(event.resetsAt == nil)
        }
    }

    @Test("Transcripts older than a day are ignored")
    func staleTranscriptIgnored() throws {
        try provider.withFixture { fixture in
            try fixture.writeTranscript(
                project: "p1",
                session: "s",
                lines: [line("2026-03-15T10:00:00.000Z", "x resets 3pm (UTC)")],
                age: 90_000
            )

            #expect(loader.lastEvent(claudeDir: fixture.root.path) == nil)
        }
    }

    @Test("Directory without projects has no event")
    func noProjects() throws {
        try provider.withFixture { fixture in
            #expect(loader.lastEvent(claudeDir: fixture.root.path) == nil)
        }
    }
}
