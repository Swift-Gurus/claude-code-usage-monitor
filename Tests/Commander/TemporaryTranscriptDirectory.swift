import Foundation

/**
 solid-name: TemporaryTranscriptDirectory
 solid-category: test-fixture
 solid-description: Creates an isolated temporary directory and writes JSONL transcripts and other files into it for transcript parsing tests.
 */
struct TemporaryTranscriptDirectory {
    let url: URL
    private let files: SessionLogFixtureDirectory

    init() throws {
        url = FileManager.default.temporaryDirectory.appendingPathComponent("Transcripts-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        files = SessionLogFixtureDirectory(root: url)
    }

    @discardableResult
    func writeTranscript(named name: String, lines: [String]) throws -> URL {
        try files.writeFile(named: "\(name).jsonl", lines: lines)
    }

    @discardableResult
    func writeText(named name: String, content: String) throws -> URL {
        try files.writeFile(named: name, lines: [content])
    }

    func remove() {
        try? FileManager.default.removeItem(at: url)
    }
}
