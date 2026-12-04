import Foundation

struct CodexDateParser {
    private let preciseFormatter: ISO8601DateFormatter
    private let fallbackFormatter: ISO8601DateFormatter

    init() {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        preciseFormatter = formatter
        fallbackFormatter = ISO8601DateFormatter()
    }

    func parse(_ raw: String) -> Date? {
        preciseFormatter.date(from: raw) ?? fallbackFormatter.date(from: raw)
    }
}
