import Foundation

/**
 solid-name: CodexRolloutFileLocator
 solid-category: service
 solid-description: Finds rollout files under the Codex sessions directory by modification date or by thread, preferring the newest file of a thread.
 */
struct CodexRolloutFileLocator: CodexRolloutLocating {
    private let paths: CodexPaths
    private let fileManager: FileManager
    private let threadIDExtractor: CodexRolloutThreadIDExtracting
    private let modificationDates: FileModificationDateReading

    init(
        paths: CodexPaths,
        fileManager: FileManager,
        threadIDExtractor: CodexRolloutThreadIDExtracting,
        modificationDates: FileModificationDateReading
    ) {
        self.paths = paths
        self.fileManager = fileManager
        self.threadIDExtractor = threadIDExtractor
        self.modificationDates = modificationDates
    }

    func rolloutURLs(modifiedSince date: Date) -> [URL] {
        rolloutFiles().filter { $0.modifiedAt >= date }.map(\.url)
    }

    func rolloutURL(threadID: String) -> URL? {
        var bestMatch: (url: URL, modifiedAt: Date)?
        for file in rolloutFiles() where threadIDExtractor.threadID(from: file.url) == threadID {
            if bestMatch.map({ file.modifiedAt > $0.modifiedAt }) ?? true {
                bestMatch = (file.url, file.modifiedAt)
            }
        }
        return bestMatch?.url
    }

    private func rolloutFiles() -> [(url: URL, modifiedAt: Date)] {
        guard let enumerator = fileManager.enumerator(
            at: paths.sessionsDirectory,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else { return [] }

        return enumerator
            .compactMap { $0 as? URL }
            .filter { $0.pathExtension == "jsonl" }
            .map { ($0, modificationDates.modificationDate(of: $0) ?? .distantPast) }
    }
}
