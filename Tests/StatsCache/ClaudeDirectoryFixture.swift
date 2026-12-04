import Foundation

/**
 solid-name: ClaudeDirectoryFixture
 solid-category: test-fixture
 solid-description: Writes a stats-cache.json file and project transcripts into a temporary .claude directory.
 */
struct ClaudeDirectoryFixture {
    let root: URL

    func writeStatsCache(_ json: String) throws {
        try json.write(to: root.appendingPathComponent("stats-cache.json"), atomically: true, encoding: .utf8)
    }

    func writeTranscript(project: String, session: String, lines: [String]) throws {
        _ = try transcriptURL(project: project, session: session, lines: lines)
    }

    /// Writes a transcript last modified `age` seconds ago.
    func writeTranscript(project: String, session: String, lines: [String], age: TimeInterval) throws {
        let url = try transcriptURL(project: project, session: session, lines: lines)
        try FileManager.default.setAttributes([.modificationDate: Date().addingTimeInterval(-age)], ofItemAtPath: url.path)
    }

    private func transcriptURL(project: String, session: String, lines: [String]) throws -> URL {
        let directory = root.appendingPathComponent("projects").appendingPathComponent(project)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent("\(session).jsonl")
        try lines.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}
