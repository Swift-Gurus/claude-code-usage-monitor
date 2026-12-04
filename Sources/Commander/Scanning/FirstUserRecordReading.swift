import Foundation

/**
 solid-name: FirstUserRecordReading
 solid-category: abstraction
 solid-description: Contract for reading the first user record found at the start of a JSONL transcript. Yields an empty record when none
   is found.
 */
protocol FirstUserRecordReading {
    func firstUserRecord(in file: URL) -> [String: Any]
}

/**
 solid-name: PrefixFirstUserRecordReader
 solid-category: service
 solid-description: Scans the prefix lines of a transcript and returns the first record whose type is user as a raw dictionary.
 */
struct PrefixFirstUserRecordReader: FirstUserRecordReading {
    private let prefixReader: JSONLPrefixReading
    private let lineLimit: Int

    init(prefixReader: JSONLPrefixReading, lineLimit: Int) {
        self.prefixReader = prefixReader
        self.lineLimit = lineLimit
    }

    func firstUserRecord(in file: URL) -> [String: Any] {
        guard let prefix = prefixReader.readPrefix(at: file) else {
            return [:]
        }
        for line in prefix.split(separator: "\n", omittingEmptySubsequences: true).prefix(lineLimit) {
            guard let lineData = line.data(using: .utf8),
                  let raw = try? JSONSerialization.jsonObject(with: lineData) as? [String: Any],
                  raw["type"] as? String == "user"
            else { continue }

            return raw
        }
        return [:]
    }
}
