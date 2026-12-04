import Foundation

/**
 solid-name: DefaultStatsBareChildFileLocator
 solid-category: service
 solid-description: Indexes a project directory once and reuses the parent to child transcript mapping for every active parent session in
   it. The index is cached until the directory changes.
 */
final class DefaultStatsBareChildFileLocator: StatsBareChildFileLocating {
    private struct CacheEntry {
        let directoryModifiedAt: Date?
        let fileCount: Int
        let filesByParent: [String: [URL]]
    }

    private let fileSystem: FileSystemProviding
    private let parents: SpawnedByParentIDReading
    private var cacheByProject: [URL: CacheEntry] = [:]

    init(fileSystem: FileSystemProviding, parents: SpawnedByParentIDReading) {
        self.fileSystem = fileSystem
        self.parents = parents
    }

    func files(parentSessionID: String, in projectDir: URL) -> [URL] {
        let directoryModifiedAt = try? projectDir.resourceValues(forKeys: [.contentModificationDateKey])
            .contentModificationDate
        // directory reading mechanis, contentModificationDateKey, includingPropertiesForKeys,
        // if mechanics arguments changes -> the class changes as well
        let files = (try? fileSystem.contentsOfDirectory(
            at: projectDir,
            includingPropertiesForKeys: []
        )) ?? []

        // caching, if the caching mechanics changes - the class changes
        if let cached = cacheByProject[projectDir],
           cached.directoryModifiedAt == directoryModifiedAt,
           cached.fileCount == files.count {
            return cached.filesByParent[parentSessionID] ?? []
        }

        let indexed = indexBareChildren(in: files)
        cacheByProject[projectDir] = CacheEntry(
            directoryModifiedAt: directoryModifiedAt,
            fileCount: files.count,
            filesByParent: indexed
        )
        return indexed[parentSessionID] ?? []
    }

    private func indexBareChildren(in files: [URL]) -> [String: [URL]] {
        var indexed: [String: [URL]] = [:]
        // searching for child sessions and using json only, if format changes -> the logic changes
        for file in files where file.pathExtension == "jsonl" {
            guard let parentID = parents.parentSessionID(of: file) else { continue }
            indexed[parentID, default: []].append(file)
        }
        return indexed
    }
}
