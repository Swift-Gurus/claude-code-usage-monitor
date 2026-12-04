import Foundation

/**
 solid-name: CachedRateLimitEventLoader
 solid-category: decorator
 solid-description: Decorates a rate limit event loader with a time-limited cache per account directory so scans repeat at most every cache period.
 */
struct CachedRateLimitEventLoader: RateLimitEventLoading {
    private let base: RateLimitEventLoading
    private let cache: ExpiringCache<RateLimitEvent?>

    init(base: RateLimitEventLoading, cache: ExpiringCache<RateLimitEvent?>) {
        self.base = base
        self.cache = cache
    }

    func lastEvent(claudeDir: String) -> RateLimitEvent? {
        cache.value(forKey: claudeDir, now: Date()) { base.lastEvent(claudeDir: claudeDir) }
    }
}
