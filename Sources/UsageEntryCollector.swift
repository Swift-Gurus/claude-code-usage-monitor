import Foundation

/**
 solid-name: UsageEntryCollector
 solid-category: crud
 solid-description: Scans date-organized usage directories and delegates each day directory on or after the cutoff to a day collector. Injects
    FileSystemProviding to replace direct FileManager.default usage.
 */
struct UsageEntryCollector: UsageEntryCollecting {
    private let fileSystem: FileSystemProviding
    private let dayParser: UsageDirectoryDayParser
    private let dayCollector: UsageDayCollector

    init(fileSystem: FileSystemProviding, dayParser: UsageDirectoryDayParser, dayCollector: UsageDayCollector) {
        self.fileSystem = fileSystem
        self.dayParser = dayParser
        self.dayCollector = dayCollector
    }

    func collectEntries(
        under root: URL,
        source: AgentSource,
        since monthStart: Date,
        accountID: UUID
    ) -> CollectedEntries {
        var result = CollectedEntries()
        guard let dateDirs = try? fileSystem.contentsOfDirectory(
            at: root, includingPropertiesForKeys: []
        ) else { return result }

        for dateDir in dateDirs {
            guard let day = dayParser.day(of: dateDir), day >= monthStart, let files = try? fileSystem.contentsOfDirectory(
                at: dateDir, includingPropertiesForKeys: []
            ) else { continue }

            let directory = UsageDayDirectory(url: dateDir, day: day, files: files)
            result.merge(dayCollector.collect(directory, source: source, accountID: accountID))
        }
        return result
    }
}
