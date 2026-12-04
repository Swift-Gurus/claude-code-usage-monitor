import Foundation

/**
 solid-name: SessionLogFixtureDirectory
 solid-category: test-fixture
 solid-description: Writes JSONL files with chosen lines and modification dates into a temporary directory.
 */
struct SessionLogFixtureDirectory {
    let root: URL

    @discardableResult
    func writeFile(named name: String, lines: [String]) throws -> URL {
        let url = root.appendingPathComponent(name)
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try Data(lines.joined(separator: "\n").utf8).write(to: url)
        return url
    }

    @discardableResult
    func writeFile(named name: String, lines: [String], modified: Date) throws -> URL {
        let url = try writeFile(named: name, lines: lines)
        try FileManager.default.setAttributes([.modificationDate: modified], ofItemAtPath: url.path)
        return url
    }
}
