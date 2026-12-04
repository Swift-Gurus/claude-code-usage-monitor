import Foundation

/**
 solid-name: JSONLFileListing
 solid-category: abstraction
 solid-description: Contract for listing the JSONL files directly inside a directory.
 */
protocol JSONLFileListing {
    func jsonlFiles(in dir: URL) -> [URL]
}

/**
 solid-name: JSONLFileLister
 solid-category: service
 solid-description: Lists the .jsonl files of a directory through the file system abstraction. Unreadable directories yield no files.
 */
struct JSONLFileLister: JSONLFileListing {
    private let fileSystem: FileSystemProviding

    init(fileSystem: FileSystemProviding) {
        self.fileSystem = fileSystem
    }

    func jsonlFiles(in dir: URL) -> [URL] {
        guard let files = try? fileSystem.contentsOfDirectory(at: dir, includingPropertiesForKeys: []) else {
            return []
        }
        return files.filter { $0.pathExtension == "jsonl" }
    }
}
