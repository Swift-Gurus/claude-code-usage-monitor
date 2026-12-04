import Foundation

/**
 solid-name: StatsCacheReaderFactory
 solid-category: factory
 solid-description: Builds the stats cache reader, a disk reader with a parser, cached for 30 seconds.
 */
struct StatsCacheReaderFactory {
    func makeReader() -> StatsCacheReading {
        CachedStatsCacheReader(
            base: StatsCacheReader(parser: StatsCacheParser()),
            cache: ExpiringCache(timeToLive: 30)
        )
    }
}
