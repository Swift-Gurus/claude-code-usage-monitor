import Foundation

/**
 solid-name: ModificationValueCache
 solid-category: service
 solid-description: Remembers a computed value per key together with the modification time it was computed for, so unchanged inputs are not
   parsed again. Not thread safe, callers use one serial queue.
 */
final class ModificationValueCache<Value> {
    private var entries: [String: (modifiedAt: Date, value: Value)] = [:]

    func modificationDate(for key: String) -> Date? {
        entries[key]?.modifiedAt
    }

    func value(for key: String) -> Value? {
        entries[key]?.value
    }

    func store(_ value: Value, modifiedAt: Date, for key: String) {
        entries[key] = (modifiedAt: modifiedAt, value: value)
    }
}
