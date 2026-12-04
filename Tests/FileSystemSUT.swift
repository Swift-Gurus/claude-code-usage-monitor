@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: FileSystemSUT
 solid-category: test-fixture
 solid-description: Prepares a temporary folder with two files and lists or creates folders through the file system provider backed by FileManager.
 */
struct FileSystemSUT {
    private let fileSystem: FileSystemProviding = FileManager.default
    private let root = FileManager.default.temporaryDirectory.appendingPathComponent("FileSystem-\(UUID().uuidString)")

    func prepare() throws {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        try Data("a".utf8).write(to: root.appendingPathComponent("a.txt"))
        try Data("b".utf8).write(to: root.appendingPathComponent("b.txt"))
    }

    func listedNames(keys: [URLResourceKey]) throws -> [String] {
        try fileSystem.contentsOfDirectory(at: root, includingPropertiesForKeys: keys)
            .map(\.lastPathComponent)
            .sorted()
    }

    func listedNamesWithOptions(keys: [URLResourceKey]) throws -> [String] {
        try fileSystem.contentsOfDirectory(at: root, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles])
            .map(\.lastPathComponent)
            .sorted()
    }

    func createFolder(named path: String) throws -> Bool {
        let url = root.appendingPathComponent(path)
        try fileSystem.createDirectory(at: url, withIntermediateDirectories: true, attributes: [:])
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) && isDirectory.boolValue
    }

    func remove() {
        try? FileManager.default.removeItem(at: root)
    }
}
