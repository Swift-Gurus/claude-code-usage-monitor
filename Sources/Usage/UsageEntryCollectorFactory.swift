import Foundation

/**
 solid-name: UsageEntryCollectorFactory
 solid-category: factory
 solid-description: Builds the usage entry collector with its directory day parser and day collector over a file system and calendar.
 */
struct UsageEntryCollectorFactory {
    func makeCollector(fileSystem: FileSystemProviding, calendar: Calendar) -> UsageEntryCollector {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return UsageEntryCollector(
            fileSystem: fileSystem,
            dayParser: UsageDirectoryDayParser(calendar: calendar, formatter: formatter),
            dayCollector: UsageDayCollector(
                metadataReader: PIDMetadataReader(),
                datReader: DatFileReader(),
                transitionReader: ModelTransitionReader(),
                subagentReader: SubagentStatsReader()
            )
        )
    }
}
