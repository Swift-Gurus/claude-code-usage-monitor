import Foundation

/**
 solid-name: JSONLPrefixReading
 solid-category: abstraction
 solid-description: Contract for reading the first lines of a JSONL file without loading the whole transcript.
 */
protocol JSONLPrefixReading {
    func readPrefix(at url: URL) -> String?
}

/**
 solid-name: JSONLPrefixReader
 solid-category: utility
 solid-description: Reads a bounded prefix of a JSONL file using configured line and byte limits.
 */
struct JSONLPrefixReader: JSONLPrefixReading {
    private let lineLimit: Int
    private let byteLimit: Int

    init(lineLimit: Int, byteLimit: Int) {
        self.lineLimit = lineLimit
        self.byteLimit = byteLimit
    }

    func readPrefix(at url: URL) -> String? {
        readJSONLPrefix(at: url, lineLimit: lineLimit, byteLimit: byteLimit)
    }
}
