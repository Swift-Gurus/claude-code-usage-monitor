import Foundation

/**
 solid-name: FileSystemModificationDateReader
 solid-category: service
 solid-description: Reads a file modification date through the file system abstraction.
 */
struct FileSystemModificationDateReader: FileModificationDateReading {
    private let fileSystem: FileSystemProviding

    init(fileSystem: FileSystemProviding) {
        self.fileSystem = fileSystem
    }

    func modificationDate(of url: URL) -> Date? {
        let attributes = try? fileSystem.attributesOfItem(atPath: url.path)
        return attributes?[.modificationDate] as? Date
    }
}
