import Foundation

/// Tracks each account's most recent rate-limit event, loaded off the main actor.
@Observable
@MainActor
final class RateLimitEventStore {
    private(set) var events: [UUID: RateLimitEvent] = [:]

    private let loader: RateLimitEventLoading
    private let runner = ReloadTaskRunner()

    init(loader: RateLimitEventLoading) {
        self.loader = loader
    }

    func reload(accounts: [Account]) {
        let eventLoader = loader
        runner.run { [weak self] in
            var loadedEvents: [UUID: RateLimitEvent] = [:]
            for account in accounts {
                if let latest = eventLoader.lastEvent(claudeDir: account.claudeDir) {
                    loadedEvents[account.id] = latest
                }
            }
            await self?.updateEvents(loadedEvents)
        }
    }

    @MainActor
    private func updateEvents(_ events: [UUID: RateLimitEvent]) {
        self.events = events
    }
}
