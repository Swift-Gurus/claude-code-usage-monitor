/**
 solid-name: RateLimitEventStoreFactory
 solid-category: factory
 solid-description: Creates the rate limit event store with the default event loader.
 */
struct RateLimitEventStoreFactory {
    @MainActor
    func makeStore() -> RateLimitEventStore {
        RateLimitEventStore(loader: RateLimitEventLoaderFactory().makeLoader())
    }
}
