import Foundation

/**
 solid-name: TimestampParsing
 solid-category: abstraction
 solid-description: Contract for turning a transcript timestamp string into a date.
 */
protocol TimestampParsing {
    func date(from string: String) -> Date?
}

/**
 solid-name: ISO8601TimestampParser
 solid-category: utility
 solid-description: Parses ISO 8601 timestamps with fractional seconds through an injected formatter.
 */
struct ISO8601TimestampParser: TimestampParsing {
    private let formatter: ISO8601DateFormatter

    init(formatter: ISO8601DateFormatter) {
        self.formatter = formatter
    }

    func date(from string: String) -> Date? {
        formatter.date(from: string)
    }
}
