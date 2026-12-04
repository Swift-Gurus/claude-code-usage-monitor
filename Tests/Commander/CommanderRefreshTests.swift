@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Commander refresh")
struct CommanderRefreshTests {
    private let lines = TranscriptLineBuilder()

    @Test("Active sessions are written as dat and agent json files named after the pid")
    func writesActiveSessionFiles() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let transcript = try fixture.writeParent(lines: [
            lines.assistant(AssistantLine(msgID: "m1", input: 1_000_000, output: 1_000_000))
        ])
        let sut = CommanderRefreshSUT(
            fixture: fixture,
            sessions: [ActiveSession(pid: 4_242, workingDir: fixture.workingDir, jsonlURL: transcript, sessionID: fixture.sessionID)]
        )

        sut.refresh()

        let names = sut.fileNames(in: sut.commanderTodayDir)
        #expect(names.contains("4242.dat"))
        #expect(names.contains("4242.agent.json"))
        #expect(sut.text(of: sut.commanderTodayDir.appendingPathComponent("4242.dat")) == "30.0 0 0 Opus 4.6\n")
        let agentJSON = try #require(try? Data(contentsOf: sut.commanderTodayDir.appendingPathComponent("4242.agent.json")))
        let agent = try JSONDecoder().decode(AgentFileData.self, from: agentJSON)
        #expect(agent.pid == 4_242)
        #expect(agent.sessionID == fixture.sessionID)
        #expect(agent.workingDir == fixture.workingDir)
        #expect(agent.contextWindow == 1_000_000)
    }

    @Test("Recent transcripts are written as synthetic pid files when no CLI usage exists")
    func writesJSONLFallbackFiles() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        try fixture.writeParent(lines: [
            lines.workingDirHeader(cwd: fixture.workingDir),
            lines.assistant(AssistantLine(msgID: "m1", input: 1_000_000, output: 1_000_000))
        ])
        let sut = CommanderRefreshSUT(fixture: fixture, sessions: [])

        sut.refresh()

        let names = sut.fileNames(in: sut.cliTodayDir)
        let dat = try #require(names.first { $0.hasSuffix(".dat") })
        let pid = try #require(Int(dat.dropLast(4)))
        #expect(pid >= 900_000 && pid < 1_900_000)
        #expect(names.contains("\(pid).agent.json"))
        #expect(sut.text(of: sut.cliTodayDir.appendingPathComponent(dat)) == "30.0 0 0 Opus 4.6\n")
    }

    @Test("Transcripts without a working directory header are skipped")
    func skipsTranscriptsWithoutCwd() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        try fixture.writeParent(lines: [lines.assistant(AssistantLine(msgID: "m1", input: 10, output: 10))])
        let sut = CommanderRefreshSUT(fixture: fixture, sessions: [])

        sut.refresh()

        #expect(sut.fileNames(in: sut.cliTodayDir).isEmpty)
    }

    @Test("Agent files of dead processes are removed")
    func removesDeadPIDFiles() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let sut = CommanderRefreshSUT(fixture: fixture, sessions: [])
        try FileManager.default.createDirectory(at: sut.commanderTodayDir, withIntermediateDirectories: true)
        let deadFile = sut.commanderTodayDir.appendingPathComponent("2000000001.agent.json")
        try Data("{}".utf8).write(to: deadFile)

        sut.refresh()

        #expect(!FileManager.default.fileExists(atPath: deadFile.path))
    }

    @Test("Cleanup removes date folders older than three months once per day")
    func removesOldDateFolders() throws {
        let fixture = try TranscriptProjectFixture()
        defer { fixture.remove() }
        let sut = CommanderRefreshSUT(fixture: fixture, sessions: [])
        let oldDir = sut.account.commanderDir.appendingPathComponent("2020-01-01")
        let recentDir = sut.account.commanderDir.appendingPathComponent(sut.todayName)
        try FileManager.default.createDirectory(at: oldDir, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: recentDir, withIntermediateDirectories: true)

        sut.refresh()

        #expect(!FileManager.default.fileExists(atPath: oldDir.path))
        #expect(FileManager.default.fileExists(atPath: recentDir.path))
        #expect(FileManager.default.fileExists(atPath: sut.account.commanderDir.appendingPathComponent(".last_cleanup").path))
    }
}
