import Foundation
import os

/**
 solid-name: ExpiringCache
 solid-category: service
 solid-description: Thread-safe cache that keeps a loaded value per key for a time to live and reloads it once it is older than that.
 */
final class ExpiringCache<Value>: @unchecked Sendable {
    private struct Entry {
        let loadedAt: Date
        let value: Value
    }

    private let timeToLive: TimeInterval
    private let entries = OSAllocatedUnfairLock<[String: Entry]>(initialState: [:])

    init(timeToLive: TimeInterval) {
        self.timeToLive = timeToLive
    }

    func value(forKey key: String, now: Date, load: () -> Value) -> Value {
        if let cached = entries.withLock({ $0[key] }), now.timeIntervalSince(cached.loadedAt) < timeToLive {
            return cached.value
        }
        let value = load()
        entries.withLock { $0[key] = Entry(loadedAt: now, value: value) }
        return value
    }
}
