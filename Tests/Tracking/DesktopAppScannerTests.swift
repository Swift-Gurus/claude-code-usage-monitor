@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Desktop app scanner")
struct DesktopAppScannerTests {
    private let session: [String: Any] = [
        "cliSessionId": "cli-1",
        "cwd": "/work/app",
        "originCwd": "/work/origin",
        "model": "claude-opus-4-7[1m]",
        "title": "Fix bug",
        "worktreeName": "calm-fox",
        "branch": "claude/calm-fox",
        "lastActivityAt": 5_000_000.0
    ]

    @Test("Maps a session file with a transcript to a desktop session")
    func mapsSession() throws {
        let sut = try DesktopAppScannerSUT()
        defer { sut.remove() }
        try sut.writeSession(named: "a", fields: session)

        let sessions = sut.makeScanner(appRunning: true, sessionsWithTranscript: ["cli-1"]).findActiveSessions()

        #expect(sessions.count == 1)
        #expect(sessions.first?.cliSessionID == "cli-1")
        #expect(sessions.first?.cwd == "/work/app")
        #expect(sessions.first?.originCwd == "/work/origin")
        #expect(sessions.first?.title == "Fix bug")
        #expect(sessions.first?.worktreeName == "calm-fox")
        #expect(sessions.first?.branch == "claude/calm-fox")
        #expect(sessions.first?.lastActivityAt == Date(timeIntervalSince1970: 5_000))
    }

    @Test("Finds nothing while the desktop app is not running")
    func appNotRunning() throws {
        let sut = try DesktopAppScannerSUT()
        defer { sut.remove() }
        try sut.writeSession(named: "a", fields: session)

        #expect(sut.makeScanner(appRunning: false, sessionsWithTranscript: ["cli-1"]).findActiveSessions().isEmpty)
    }

    @Test("Skips sessions without a transcript")
    func withoutTranscript() throws {
        let sut = try DesktopAppScannerSUT()
        defer { sut.remove() }
        try sut.writeSession(named: "a", fields: session)

        #expect(sut.makeScanner(appRunning: true, sessionsWithTranscript: []).findActiveSessions().isEmpty)
    }

    @Test("Skips archived sessions and sessions missing an id or a directory")
    func ignoredSessions() throws {
        let sut = try DesktopAppScannerSUT()
        defer { sut.remove() }
        try sut.writeSession(named: "archived", fields: session.merging(["isArchived": true]) { _, new in new })
        try sut.writeSession(named: "no-id", fields: session.merging(["cliSessionId": ""]) { _, new in new })
        try sut.writeSession(named: "no-cwd", fields: session.merging(["cwd": ""]) { _, new in new })

        #expect(sut.makeScanner(appRunning: true, sessionsWithTranscript: ["cli-1", ""]).findActiveSessions().isEmpty)
    }

    @Test("Original directory defaults to the working directory")
    func originDefaultsToCwd() throws {
        let sut = try DesktopAppScannerSUT()
        defer { sut.remove() }
        try sut.writeSession(named: "a", fields: session.filter { $0.key != "originCwd" })

        let sessions = sut.makeScanner(appRunning: true, sessionsWithTranscript: ["cli-1"]).findActiveSessions()

        #expect(sessions.first?.originCwd == "/work/app")
    }
}
