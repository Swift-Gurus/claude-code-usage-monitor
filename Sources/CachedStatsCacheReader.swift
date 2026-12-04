import Foundation

/**
 solid-name: CachedStatsCacheReader
 solid-category: decorator
 solid-description: Decorates a stats cache reader with a time-limited cache per account directory so the file is re-read at most every cache period.
 */
struct CachedStatsCacheReader: StatsCacheReading {
    private let base: StatsCacheReading
    private let cache: ExpiringCache<StatsCache?>

    init(base: StatsCacheReading, cache: ExpiringCache<StatsCache?>) {
        self.base = base
        self.cache = cache
    }

    func read(claudeDirectory: String) -> StatsCache? {
        cache.value(forKey: claudeDirectory, now: Date()) { base.read(claudeDirectory: claudeDirectory) }
    }
}
