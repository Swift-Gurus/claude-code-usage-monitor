@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Bare child parsing")
struct BareChildParsingTests {
    private let sut = ClaudeTranscriptSUT()
    private let lines = TranscriptLineBuilder()
    private let bare = BareChildTranscriptLines()
    private let parentID = "ba4ea8bf-0000-0000-0000-000000000000"

    @Test("Bare session with matching parent ID is captured")
    func matchingParent() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        let bareID = "2687fd16-0000-0000-0000-000000000000"
        try dir.writeTranscript(named: bareID, lines: [lines.spawnedByUser(parentID: parentID), sonnetLine(input: 100_000, output: 10_000)])

        let results = sut.parseBareChildren(parentSessionID: parentID, in: dir.url)

        #expect(results.count == 1)
        #expect(results[0].agentID == bareID)
        #expect(results[0].sourceLabel == "Hook")
        #expect(results[0].model == "Sonnet 4.6")
    }

    @Test("Session with different parent ID is excluded")
    func wrongParent() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        let otherParent = "deadbeef-0000-0000-0000-000000000000"
        try dir.writeTranscript(named: "child-01", lines: [lines.spawnedByUser(parentID: otherParent), sonnetLine(input: 100_000, output: 10_000)])

        #expect(sut.parseBareChildren(parentSessionID: parentID, in: dir.url).isEmpty)
    }

    @Test("CLI session (not sdk-cli) is excluded")
    func cliSessionExcluded() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        try dir.writeTranscript(named: "main-session", lines: [bare.cliUser(), sonnetLine(input: 100_000, output: 10_000)])

        #expect(sut.parseBareChildren(parentSessionID: parentID, in: dir.url).isEmpty)
    }

    @Test("Parent session file is skipped")
    func skipsParentFile() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        try dir.writeTranscript(named: parentID, lines: [lines.spawnedByUser(parentID: parentID), sonnetLine(input: 100_000, output: 10_000)])

        #expect(sut.parseBareChildren(parentSessionID: parentID, in: dir.url).isEmpty)
    }

    @Test("Bare session with no assistant messages is skipped")
    func emptySessionSkipped() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        try dir.writeTranscript(named: "empty-child", lines: [lines.spawnedByUser(parentID: parentID)])

        #expect(sut.parseBareChildren(parentSessionID: parentID, in: dir.url).isEmpty)
    }

    @Test("Multiple bare children for same parent all captured")
    func multipleChildren() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        try dir.writeTranscript(named: "child-a", lines: [
            lines.spawnedByUser(parentID: parentID),
            lines.assistant(AssistantLine(msgID: "m1", model: "claude-opus-4-6", input: 1_000_000, output: 1_000_000))
        ])
        try dir.writeTranscript(named: "child-b", lines: [
            lines.spawnedByUser(parentID: parentID),
            lines.assistant(AssistantLine(msgID: "m2", model: "claude-haiku-4-5-20251001", input: 500_000, output: 100_000))
        ])

        let results = sut.parseBareChildren(parentSessionID: parentID, in: dir.url)

        #expect(Set(results.map(\.agentID)) == ["child-a", "child-b"])
        #expect(results.allSatisfy { $0.sourceLabel == "Hook" })
    }

    @Test("Queue-operation prefix lines before first user event are ignored")
    func queueOperationPrefix() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        try dir.writeTranscript(named: "child-q", lines: [
            bare.queueOperation("enqueue", sessionID: "child-q"),
            bare.queueOperation("dequeue", sessionID: "child-q"),
            lines.spawnedByUser(parentID: parentID),
            sonnetLine(input: 50_000, output: 5_000)
        ])

        let results = sut.parseBareChildren(parentSessionID: parentID, in: dir.url)

        #expect(results.map(\.agentID) == ["child-q"])
    }

    @Test("AI title is captured as description")
    func aiTitleCaptured() throws {
        let dir = try TemporaryTranscriptDirectory()
        defer { dir.remove() }
        try dir.writeTranscript(named: "titled-child", lines: [
            lines.spawnedByUser(parentID: parentID),
            bare.aiTitle("Swift Frontmatter Correction", sessionID: "titled-child"),
            sonnetLine(input: 10_000, output: 1_000)
        ])

        let results = sut.parseBareChildren(parentSessionID: parentID, in: dir.url)

        #expect(results.map(\.description) == ["Swift Frontmatter Correction"])
    }

    @Test("Real solid-coder session finds bare children (integration)")
    func realData() {
        let projDir = URL(fileURLWithPath: "/Users/crowea/.claude/projects/-Users-crowea-Developer-Swift-Gurus-solid-coder")
        let realParentID = "ba4ea8bf-57ad-4e40-bad0-f09aaaedc240"
        guard FileManager.default.fileExists(atPath: projDir.path),
              FileManager.default.fileExists(atPath: projDir.appendingPathComponent("\(realParentID).jsonl").path)
        else { return }

        let results = sut.parseBareChildren(parentSessionID: realParentID, in: projDir)

        #expect(results.count >= 2, "expected at least 2 bare children (ce89e1e4, 2687fd16)")
        #expect(results.allSatisfy { $0.sourceLabel == "Hook" })
        let ids = Set(results.map(\.agentID))
        #expect(ids.contains("2687fd16-33ff-4433-9197-249a79f550d1"))
        #expect(ids.contains("ce89e1e4-b5ca-4ac5-a7b2-c3db6807770c"))
    }

    private func sonnetLine(input: Int, output: Int) -> String {
        lines.assistant(AssistantLine(msgID: "m1", model: "claude-sonnet-4-6", input: input, output: output))
    }
}
