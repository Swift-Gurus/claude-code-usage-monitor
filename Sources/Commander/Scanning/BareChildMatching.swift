import Foundation

/**
 solid-name: BareChildMatching
 solid-category: abstraction
 solid-description: Contract for deciding whether a transcript is a bare child session spawned by a given parent session.
 */
protocol BareChildMatching {
    func isBareChild(_ file: URL, parentSessionID: String) -> Bool
}

/**
 solid-name: SpawnedByBareChildMatcher
 solid-category: service
 solid-description: Detects bare sdk-cli hook sessions that are linked to their parent via a spawned-by prefix in the first user message.
 */
struct SpawnedByBareChildMatcher: BareChildMatching {
    private let firstUserRecords: FirstUserRecordReading

    init(firstUserRecords: FirstUserRecordReading) {
        self.firstUserRecords = firstUserRecords
    }

    func isBareChild(_ file: URL, parentSessionID: String) -> Bool {
        let record = firstUserRecords.firstUserRecord(in: file)
        guard record["entrypoint"] as? String == "sdk-cli",
              let message = record["message"] as? [String: Any],
              let content = message["content"] as? String
        else { return false }

        return content.hasPrefix("# spawned-by: \(parentSessionID)")
    }
}
