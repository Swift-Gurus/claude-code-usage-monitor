import Foundation

/**
 solid-name: JSONLHeaderReading
 solid-category: abstraction
 solid-description: Contract for reading the first parsed records of a JSONL file without loading the whole transcript.
 */
protocol JSONLHeaderReading {
    func readHeaderRecords(at url: URL) -> [[String: Any]]
}
