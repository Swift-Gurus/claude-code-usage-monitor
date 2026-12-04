import Foundation

/**
 solid-name: ChangedTranscriptFinding
 solid-category: abstraction
 solid-description: Contract for finding recently modified transcripts under a projects directory that changed since they were last seen.
 */
protocol ChangedTranscriptFinding {
    func changedTranscripts(in projectsDir: URL) -> [URL]
}

/**
 solid-name: RecentChangedTranscriptFinder
 solid-category: service
 solid-description: Lists transcripts of every project folder modified within the last day and not yet registered with the modification
   time cache.
 */
struct RecentChangedTranscriptFinder: ChangedTranscriptFinding {
    private let fileSystem: FileSystemProviding
    private let mtimeCache: JSONLMtimeCaching

    init(fileSystem: FileSystemProviding, mtimeCache: JSONLMtimeCaching) {
        self.fileSystem = fileSystem
        self.mtimeCache = mtimeCache
    }

    func changedTranscripts(in projectsDir: URL) -> [URL] {
        guard let projectDirs = try? fileSystem.contentsOfDirectory(at: projectsDir, includingPropertiesForKeys: []) else {
            return []
        }
        let now = Date()
        var changed: [URL] = []
        for projectDir in projectDirs {
            guard let files = try? fileSystem.contentsOfDirectory(
                at: projectDir,
                includingPropertiesForKeys: [.contentModificationDateKey]
            ) else { continue }

            for file in files where file.pathExtension == "jsonl" {
                guard let attrs = try? file.resourceValues(forKeys: [.contentModificationDateKey]),
                      let mtime = attrs.contentModificationDate,
                      now.timeIntervalSince(mtime) < 86_400,
                      mtimeCache.registerChange(path: file.path, modifiedAt: mtime)
                else { continue }

                changed.append(file)
            }
        }
        return changed
    }
}
