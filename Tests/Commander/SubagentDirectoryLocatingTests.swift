@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Subagent directory locating")
struct SubagentDirectoryLocatingTests {
    private let sut = ClaudeTranscriptSUT()
    private let lines = TranscriptLineBuilder()

    @Test("Main and worktree subagent directories are returned with worktree names")
    func findsMainAndWorktreeDirs() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        try fixture.writeSubagent(named: "agent-main", lines: [lines.assistant(AssistantLine(msgID: "a", output: 1))])
        try fixture.writeWorktreeSubagent(
            worktree: "wt-one",
            named: "agent-wt",
            lines: [lines.assistant(AssistantLine(msgID: "b", output: 1))]
        )

        let dirs = sut.findSubagentDirs(
            sessionID: fixture.sessionID,
            workingDir: fixture.workingDir,
            projectsDir: fixture.projectsDir
        )

        #expect(dirs.count == 2)
        #expect(dirs.first { $0.worktreeName == nil }?.dir.path == fixture.subagentsDir.path)
        let worktreeDir = dirs.first { $0.worktreeName == "wt-one" }?.dir
        #expect(worktreeDir?.resolvingSymlinksInPath().path == fixture.worktreeSubagentsDir(named: "wt-one").resolvingSymlinksInPath().path)
    }

    @Test("Sessions without subagent folders yield no directories")
    func noDirectories() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        try fixture.writeParent(lines: [lines.assistant(AssistantLine(msgID: "a", output: 1))])

        let dirs = sut.findSubagentDirs(
            sessionID: fixture.sessionID,
            workingDir: fixture.workingDir,
            projectsDir: fixture.projectsDir
        )

        #expect(dirs.isEmpty)
    }

    @Test("Project root resolution walks up to the directory that owns the transcript")
    func resolvesProjectRoot() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        try fixture.writeParent(lines: [lines.assistant(AssistantLine(msgID: "a", output: 1))])

        let resolved = sut.resolveProjectRoot(
            workingDir: "/work/app/scripts/deep",
            sessionID: fixture.sessionID,
            projectsDir: fixture.projectsDir
        )

        #expect(resolved == "/work/app")
    }

    @Test("Project root resolution keeps the working directory when nothing matches")
    func keepsWorkingDirWithoutMatch() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }

        let resolved = sut.resolveProjectRoot(
            workingDir: "/work/other",
            sessionID: "missing",
            projectsDir: fixture.projectsDir
        )

        #expect(resolved == "/work/other")
    }
}
