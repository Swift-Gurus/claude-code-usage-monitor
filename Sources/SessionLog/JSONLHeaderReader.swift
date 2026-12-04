import Foundation

/**
 solid-name: JSONLHeaderReader
 solid-category: service
 solid-description: Parses the first complete lines of a JSONL file into dictionaries, dropping malformed lines.
 */
struct JSONLHeaderReader: JSONLHeaderReading {
    private let lineLimit: Int
    private let byteLimit = 4 * 1_024 * 1_024

    init(lineLimit: Int) {
        self.lineLimit = lineLimit
    }

    func readHeaderRecords(at url: URL) -> [[String: Any]] {
        guard let prefix = readJSONLPrefix(at: url, lineLimit: lineLimit, byteLimit: byteLimit) else {
            return []
        }

        return prefix
            .split(separator: "\n")
            .prefix(lineLimit)
            .compactMap { line in
                (try? JSONSerialization.jsonObject(with: Data(line.utf8))) as? [String: Any]
            }
    }
}
