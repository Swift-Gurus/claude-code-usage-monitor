import Foundation

/**
 solid-name: FileSystemProviding
 solid-category: abstraction
 solid-description: Contract for file system operations used across Commander subsystems. Abstracts directory listing, creation, removal,
   existence checks, and attribute reading to enable testability.
 */
protocol FileSystemProviding {
    var homeDirectoryForCurrentUser: URL { get }

    /// An empty `keys` list prefetches no resource values.
    func contentsOfDirectory(
        at url: URL,
        includingPropertiesForKeys keys: [URLResourceKey],
        options mask: FileManager.DirectoryEnumerationOptions
    ) throws -> [URL]
    /// Empty `attributes` create the directory with the default attributes.
    func createDirectory(at url: URL, withIntermediateDirectories createIntermediates: Bool, attributes: [FileAttributeKey: Any]) throws
    func removeItem(at url: URL) throws
    func fileExists(atPath path: String) -> Bool
    func attributesOfItem(atPath path: String) throws -> [FileAttributeKey: Any]
}

extension FileSystemProviding {
    func contentsOfDirectory(at url: URL, includingPropertiesForKeys keys: [URLResourceKey]) throws -> [URL] {
        try contentsOfDirectory(at: url, includingPropertiesForKeys: keys, options: [])
    }
}
