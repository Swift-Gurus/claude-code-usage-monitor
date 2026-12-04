@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Parent tool counting")
struct ParentToolCountingTests {
    private let sut = ClaudeTranscriptSUT()
    private let lines = TranscriptLineBuilder()

    @Test("Counts every tool call of assistant entries by name")
    func countsToolCalls() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        try fixture.writeParent(lines: [
            lines.assistant(AssistantLine(msgID: "m1", output: 1, content: [
                lines.toolUse(id: "t1", name: "Read"),
                lines.toolUse(id: "t2", name: "Read"),
                lines.toolUse(id: "t3", name: "Bash")
            ])),
            lines.assistant(AssistantLine(msgID: "m2", output: 1, content: [lines.toolUse(id: "t4", name: "Read")])),
            lines.toolResult(toolUseID: "t1")
        ])

        let counts = sut.parseParentTools(
            sessionID: fixture.sessionID,
            workingDir: fixture.workingDir,
            projectsDir: fixture.projectsDir
        )

        #expect(counts == ["Read": 3, "Bash": 1])
    }

    @Test("Missing transcript yields no counts")
    func missingTranscript() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }

        let counts = sut.parseParentTools(
            sessionID: fixture.sessionID,
            workingDir: fixture.workingDir,
            projectsDir: fixture.projectsDir
        )

        #expect(counts.isEmpty)
    }
}
