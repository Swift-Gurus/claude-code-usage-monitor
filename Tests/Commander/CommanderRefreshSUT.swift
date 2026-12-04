@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CommanderRefreshSUT
 solid-category: test-fixture
 solid-description: Runs one Commander refresh cycle against a temporary Claude directory and exposes the files it wrote.
 */
struct CommanderRefreshSUT {
    let fixture: TranscriptProjectFixture
    let sessions: [ActiveSession]

    var account: Account {
        Account(name: "Test", claudeDir: fixture.root.path)
    }

    var todayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    var commanderTodayDir: URL {
        account.commanderDir.appendingPathComponent(todayName)
    }

    var cliTodayDir: URL {
        account.usageDir.appendingPathComponent(todayName)
    }

    func refresh() {
        CommanderSupportFactory()
            .make(sessionFinder: ActiveSessionFinderStub(sessions: sessions))
            .refreshFiles(accounts: [account])
    }

    func fileNames(in dir: URL) -> [String] {
        ((try? FileManager.default.contentsOfDirectory(atPath: dir.path)) ?? []).sorted()
    }

    func text(of url: URL) -> String? {
        try? String(contentsOf: url, encoding: .utf8)
    }
}
