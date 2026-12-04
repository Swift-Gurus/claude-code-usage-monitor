import Foundation

/// Maps the non-optional provider parameters back to the optional Foundation ones: no keys and no attributes become nil.
extension FileManager: FileSystemProviding {
    func contentsOfDirectory(
        at url: URL,
        includingPropertiesForKeys keys: [URLResourceKey],
        options mask: DirectoryEnumerationOptions
    ) throws -> [URL] {
        try contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: keys.isEmpty ? nil : keys,
            options: mask
        )
    }

    func createDirectory(at url: URL, withIntermediateDirectories createIntermediates: Bool, attributes: [FileAttributeKey: Any]) throws {
        try createDirectory(
            at: url,
            withIntermediateDirectories: createIntermediates,
            attributes: attributes.isEmpty ? nil : attributes
        )
    }
}
