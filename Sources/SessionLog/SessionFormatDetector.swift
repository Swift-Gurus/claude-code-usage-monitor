import Foundation

/**
 solid-name: SessionFormatDetector
 solid-category: service
 solid-description: Detects Codex by a session_meta header record, Claude by any other record, nothing when empty.
 */
struct SessionFormatDetector: SessionFormatDetecting {
    private let headerReader: JSONLHeaderReading

    init(headerReader: JSONLHeaderReading) {
        self.headerReader = headerReader
    }

    func detectFormat(of file: URL) -> StatsSessionFile.Format? {
        let records = headerReader.readHeaderRecords(at: file)
        guard !records.isEmpty else {
            return nil
        }
        return records.contains { $0["type"] as? String == "session_meta" } ? .codex : .claude
    }
}
