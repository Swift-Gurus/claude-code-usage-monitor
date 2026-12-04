import Foundation

/**
 solid-name: RateLimitEventLoaderFactory
 solid-category: factory
 solid-description: Builds the rate limit event loader, a scanner over the real file system with the reset time parsers, cached for 30 seconds.
 */
struct RateLimitEventLoaderFactory {
    func makeLoader() -> RateLimitEventLoading {
        let timestampParser = ISO8601DateFormatter()
        timestampParser.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let resetParser = RateLimitResetTimeParser(
            clockParser: ClockTimeParser(calendar: .current),
            calendar: .current
        )
        return CachedRateLimitEventLoader(
            base: RateLimitScanner(
                fileSystem: FileManager.default,
                transcriptParser: RateLimitTranscriptParser(resetParser: resetParser, timestampParser: timestampParser)
            ),
            cache: ExpiringCache(timeToLive: 30)
        )
    }
}
