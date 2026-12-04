import Foundation

/**
 solid-name: JSONLSessionParsing
 solid-category: abstraction
 solid-description: Contract for parsing JSONL session files into aggregated usage data.
 */
protocol JSONLSessionParsing {
    func parseSession(at url: URL, sessionID: String, workingDir: String) -> SessionUsage?
}
