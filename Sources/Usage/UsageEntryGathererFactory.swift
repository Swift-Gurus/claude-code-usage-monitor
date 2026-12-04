import Foundation

/**
 solid-name: UsageEntryGathererFactory
 solid-category: factory
 solid-description: Builds a usage entry gatherer over the real file system for a given set of scan targets.
 */
struct UsageEntryGathererFactory {
    func makeGatherer(targets: UsageScanTargetProviding, calendar: Calendar) -> UsageEntryGatherer {
        UsageEntryGatherer(
            targets: targets,
            collector: UsageEntryCollectorFactory().makeCollector(fileSystem: FileManager.default, calendar: calendar),
            calendar: calendar
        )
    }
}
