import Foundation

/**
 solid-name: TranscriptProjectFixture
 solid-category: test-fixture
 solid-description: Lays out a temporary Claude projects directory (parent transcripts, subagent folders, worktree folders) for parsing tests.
 */
struct TranscriptProjectFixture {
    let root: URL
    let workingDir = "/work/app"
    let sessionID = "session-1"
    private let files: SessionLogFixtureDirectory

    var projectsDir: URL {
        root.appendingPathComponent("projects")
    }

    var projectDir: URL {
        projectsDir.appendingPathComponent("-work-app")
    }

    var subagentsDir: URL {
        projectDir.appendingPathComponent(sessionID).appendingPathComponent("subagents")
    }

    var parentTranscript: URL {
        projectDir.appendingPathComponent("\(sessionID).jsonl")
    }

    init() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("TranscriptProject-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        files = SessionLogFixtureDirectory(root: root)
    }

    func worktreeSubagentsDir(named name: String) -> URL {
        projectsDir.appendingPathComponent("-work-app--claude-worktrees-\(name)")
            .appendingPathComponent(sessionID)
            .appendingPathComponent("subagents")
    }

    @discardableResult
    func writeParent(lines: [String]) throws -> URL {
        try files.writeFile(named: "projects/-work-app/\(sessionID).jsonl", lines: lines)
    }

    @discardableResult
    func writeSubagent(named name: String, lines: [String]) throws -> URL {
        try files.writeFile(named: "projects/-work-app/\(sessionID)/subagents/\(name).jsonl", lines: lines)
    }

    @discardableResult
    func writeWorktreeSubagent(worktree: String, named name: String, lines: [String]) throws -> URL {
        try files.writeFile(
            named: "projects/-work-app--claude-worktrees-\(worktree)/\(sessionID)/subagents/\(name).jsonl",
            lines: lines
        )
    }

    @discardableResult
    func writeProjectFile(named name: String, lines: [String]) throws -> URL {
        try files.writeFile(named: "projects/-work-app/\(name).jsonl", lines: lines)
    }

    func remove() {
        try? FileManager.default.removeItem(at: root)
    }
}
