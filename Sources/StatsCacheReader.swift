import Foundation

/**
 solid-name: StatsCacheReading
 solid-category: abstraction
 solid-description: Contract for reading cached Claude usage statistics for an account directory.
 */
protocol StatsCacheReading: Sendable {
    func read(claudeDirectory: String) -> StatsCache?
}

/**
 solid-name: StatsCacheReader
 solid-category: crud
 solid-description: Reads cached Claude usage statistics for account dashboards and usage summaries.
 */
struct StatsCacheReader: StatsCacheReading {
    private let parser: StatsCacheParser

    init(parser: StatsCacheParser) {
        self.parser = parser
    }

    func read(claudeDirectory: String) -> StatsCache? {
        let url = URL(fileURLWithPath: claudeDirectory).appendingPathComponent("stats-cache.json")
        return (try? Data(contentsOf: url)).flatMap { parser.parse($0) }
    }
}
