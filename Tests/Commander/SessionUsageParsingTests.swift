@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Session usage parsing")
struct SessionUsageParsingTests {
    private let sut = ClaudeTranscriptSUT()
    private let lines = TranscriptLineBuilder()

    @Test("Cost, context percent, model and timestamps come from the transcript")
    func aggregatesUsage() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let url = try fixture.writeParent(lines: [
            lines.assistant(AssistantLine(
                msgID: "m1",
                input: 100_000,
                output: 1_000,
                cacheWrite: 50_000,
                cacheRead: 50_000,
                timestamp: "2026-01-01T10:00:00.000Z"
            )),
            lines.toolResult(toolUseID: "none", timestamp: "2026-01-01T10:05:00.000Z")
        ])

        let usage = try #require(sut.parseSession(at: url, sessionID: fixture.sessionID, workingDir: fixture.workingDir))

        // 100k*5 + 1k*25 + 50k*6.25 + 50k*0.5 per MTok
        #expect(abs(usage.costUSD - 0.8625) < 0.0001)
        #expect(usage.model == "claude-opus-4-6")
        #expect(usage.displayModel == "Opus 4.6")
        #expect(usage.contextPercent == 20)
        #expect(usage.sessionID == fixture.sessionID)
        #expect(usage.workingDir == fixture.workingDir)
        #expect(usage.lastUpdatedAt.timeIntervalSince(usage.startedAt) == 300)
    }

    @Test("Last entry per message ID wins")
    func lastEntryWins() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let url = try fixture.writeParent(lines: [
            lines.assistant(AssistantLine(msgID: "m1", input: 10, output: 5)),
            lines.assistant(AssistantLine(msgID: "m1", input: 1_000_000, output: 1_000_000))
        ])

        let usage = try #require(sut.parseSession(at: url, sessionID: fixture.sessionID, workingDir: fixture.workingDir))

        #expect(abs(usage.costUSD - 30.0) < 0.0001)
        #expect(usage.contextPercent == 100)
    }

    @Test("Structured patch results supersede the input based line counts")
    func structuredPatchLines() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let edit = lines.toolUse(id: "t1", name: "Edit", input: lines.editInput(old: "a", new: "b\\nc\\nd"))
        let url = try fixture.writeParent(lines: [
            lines.assistant(AssistantLine(msgID: "m1", output: 10, content: [edit])),
            lines.toolResult(toolUseID: "t1", patchLines: ["+x", "+y", "-z", " ctx"])
        ])

        let usage = try #require(sut.parseSession(at: url, sessionID: fixture.sessionID, workingDir: fixture.workingDir))

        #expect(usage.linesAdded == 2)
        #expect(usage.linesRemoved == 1)
    }

    @Test("Unresolved Edit and Write calls fall back to input line counts")
    func inputFallbackLines() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let edit = lines.toolUse(id: "t1", name: "Edit", input: lines.editInput(old: "a\\nb", new: "c\\nd\\ne"))
        let write = lines.toolUse(id: "t2", name: "Write", input: lines.writeInput(content: "1\\n2\\n3\\n4"))
        let url = try fixture.writeParent(lines: [
            lines.assistant(AssistantLine(msgID: "m1", output: 10, content: [edit, write]))
        ])

        let usage = try #require(sut.parseSession(at: url, sessionID: fixture.sessionID, workingDir: fixture.workingDir))

        #expect(usage.linesAdded == 7)
        #expect(usage.linesRemoved == 2)
    }

    @Test("Cost stays the parent cost when the default projects directory has no subagents")
    func parentCostWithoutSubagents() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let url = try fixture.writeParent(lines: [lines.assistant(AssistantLine(msgID: "m1", output: 1_000_000))])

        let usage = try #require(sut.parseSession(at: url, sessionID: fixture.sessionID, workingDir: fixture.workingDir))

        // 1M output on Opus = $25
        #expect(abs(usage.costUSD - 25.0) < 0.0001)
    }

    @Test("Transcripts without output tokens yield no usage")
    func noOutputTokens() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let url = try fixture.writeParent(lines: [lines.assistant(AssistantLine(msgID: "m1", input: 10))])

        #expect(sut.parseSession(at: url, sessionID: fixture.sessionID, workingDir: fixture.workingDir) == nil)
    }

    @Test("Missing transcript yields no usage")
    func missingFile() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }

        let usage = sut.parseSession(at: fixture.parentTranscript, sessionID: fixture.sessionID, workingDir: fixture.workingDir)

        #expect(usage == nil)
    }
}
