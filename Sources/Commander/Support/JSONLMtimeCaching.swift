import Foundation

/**
 solid-name: JSONLMtimeCaching
 solid-category: abstraction
 solid-description: Contract for remembering the modification time of processed transcripts so unchanged files are skipped.
 */
protocol JSONLMtimeCaching {
    /// Returns true when the file changed since it was last seen, and records the new modification time.
    func registerChange(path: String, modifiedAt: Date) -> Bool
}

/**
 solid-name: JSONLMtimeCache
 solid-category: service
 solid-description: In memory modification time cache keyed by transcript path.
 */
final class JSONLMtimeCache: JSONLMtimeCaching {
    private var modificationDates: [String: Date] = [:]

    func registerChange(path: String, modifiedAt: Date) -> Bool {
        if let cached = modificationDates[path], cached == modifiedAt {
            return false
        }
        modificationDates[path] = modifiedAt
        return true
    }
}
