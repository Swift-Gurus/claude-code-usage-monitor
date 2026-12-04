@testable import ClaudeUsageBarLib
import Foundation
import SQLite3

/**
 solid-name: CodexHomeFixture
 solid-category: test-fixture
 solid-description: Writes rollout files, the session index and the state database of a temporary Codex home.
 */
struct CodexHomeFixture {
    let root: URL

    var paths: CodexPaths {
        CodexPaths(homeDirectory: root)
    }

    @discardableResult
    func writeRollout(threadID: String, lines: [String]) throws -> URL {
        try writeRollout(threadID: threadID, lines: lines, modified: Date())
    }

    @discardableResult
    func writeRollout(threadID: String, lines: [String], modified: Date) throws -> URL {
        try writeRollout(threadID: threadID, lines: lines, modified: modified, folder: "2025/01/01")
    }

    @discardableResult
    func writeRollout(threadID: String, lines: [String], modified: Date, folder: String) throws -> URL {
        let name = "rollout-2025-01-01T00-00-00-\(threadID).jsonl"
        let url = paths.sessionsDirectory.appendingPathComponent(folder).appendingPathComponent(name)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(lines.joined(separator: "\n").utf8).write(to: url)
        try FileManager.default.setAttributes([.modificationDate: modified], ofItemAtPath: url.path)
        return url
    }

    func writeSessionIndex(_ lines: [String]) throws {
        try Data(lines.joined(separator: "\n").utf8).write(to: paths.sessionIndexURL)
    }

    func createStateDatabase(statements: [String]) throws {
        var database: OpaquePointer?
        guard sqlite3_open(paths.stateDatabaseURL.path, &database) == SQLITE_OK else {
            throw CodexHomeFixtureError.databaseUnavailable
        }
        defer { sqlite3_close(database) }
        for statement in statements where sqlite3_exec(database, statement, nil, nil, nil) != SQLITE_OK {
            throw CodexHomeFixtureError.statementFailed(statement)
        }
    }
}
