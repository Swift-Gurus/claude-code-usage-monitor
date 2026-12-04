import Foundation

/**
 solid-name: DirectoryLatestModificationFinder
 solid-category: service
 solid-description: Reads file modification dates in directories through the file system abstraction and reports the latest one.
 */
struct DirectoryLatestModificationFinder: LatestModificationFinding {
    private let fileSystem: FileSystemProviding
    private let modificationKey = URLResourceKey.contentModificationDateKey

    init(fileSystem: FileSystemProviding) {
        self.fileSystem = fileSystem
    }

    func latestModification(inDirectories directories: [URL]) -> Date? {
        // 28. calculation of the max time
        // 35. calculation of max time
        directories.compactMap { modificationDates(in: $0).max() }.max()
    }

    func latestTranscriptModification(in projectDir: URL, excludingSessionID sessionID: String) -> Date? {
        // Also factor in project-root JSONL mtimes to catch bare session changes.
        // Only consider files other than the parent session itself.
        // 36. reading, if read from SQL -> this is need to be changed
        // 37. format desicions .json
        modificationDates(in: projectDir) { file in
            file.pathExtension == "jsonl" && file.deletingPathExtension().lastPathComponent != sessionID
        }.max()
    }

    private func modificationDates(in directory: URL, where isIncluded: (URL) -> Bool = { _ in true }) -> [Date] {
        let files = (try? fileSystem.contentsOfDirectory(at: directory, includingPropertiesForKeys: [modificationKey])) ?? []
        return files.filter(isIncluded).compactMap { try? $0.resourceValues(forKeys: [modificationKey]).contentModificationDate }
    }
}
