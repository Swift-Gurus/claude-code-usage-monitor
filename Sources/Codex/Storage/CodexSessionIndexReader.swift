import Foundation

/**
 solid-name: CodexSessionIndexReader
 solid-category: service
 solid-description: Reads the session index file into thread titles keyed by thread identifier, skipping rows without an identifier.
 */
struct CodexSessionIndexReader: CodexSessionTitleReading {
    private let paths: CodexPaths
    private let decoder: CodexJSONLDecoding

    init(paths: CodexPaths, decoder: CodexJSONLDecoding) {
        self.paths = paths
        self.decoder = decoder
    }

    func indexedSessionTitles() -> [String: String] {
        var result: [String: String] = [:]
        for row in decoder.decodeLines(at: paths.sessionIndexURL, as: CodexSessionIndexRow.self) where !row.id.isEmpty {
            result[row.id] = row.threadName ?? ""
        }
        return result
    }
}
