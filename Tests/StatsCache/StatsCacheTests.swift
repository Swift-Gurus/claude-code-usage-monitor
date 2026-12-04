@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("StatsCache")
struct StatsCacheTests {
    private let provider = ClaudeDirectoryProvider()
    private let calendar = Calendar.current

    private var march15: Date {
        calendar.date(from: DateComponents(year: 2_026, month: 3, day: 15, hour: 12)) ?? Date()
    }

    @Test("Reader parses totals, activity, tokens and model usage")
    func readsTotals() throws {
        try provider.withFixture { fixture in
            try fixture.writeStatsCache(StatsCacheJSON().content)

            let stats = try #require(StatsCacheReaderFactory().makeReader().read(claudeDirectory: fixture.root.path))

            #expect(stats.totalSessions == 7)
            #expect(stats.totalMessages == 120)
            #expect(stats.dailyActivity.count == 3)
            #expect(stats.dailyModelTokens.count == 4)
            #expect(stats.modelUsage.count == 1)
            #expect(stats.totalOutputTokens == 20)
            #expect(stats.totalInputTokens == 80)
        }
    }

    @Test("Reader returns nil when the file is missing")
    func missingFile() throws {
        try provider.withFixture { fixture in
            #expect(StatsCacheReaderFactory().makeReader().read(claudeDirectory: fixture.root.path) == nil)
        }
    }

    @Test("Reader serves the cached stats within the cache period")
    func cachesWithinPeriod() throws {
        try provider.withFixture { fixture in
            let reader = StatsCacheReaderFactory().makeReader()
            try fixture.writeStatsCache(StatsCacheJSON().content)
            _ = reader.read(claudeDirectory: fixture.root.path)
            try fixture.writeStatsCache(#"{"totalSessions": 1}"#)

            let stats = try #require(reader.read(claudeDirectory: fixture.root.path))

            #expect(stats.totalSessions == 7)
        }
    }

    @Test("Monthly daily tokens sum all models per day of the current month")
    func monthlyDailyTokens() throws {
        try provider.withFixture { fixture in
            try fixture.writeStatsCache(StatsCacheJSON().content)
            let stats = try #require(StatsCacheReaderFactory().makeReader().read(claudeDirectory: fixture.root.path))

            let daily = stats.monthlyDailyTokens(calendar: calendar, now: march15)

            #expect(daily == [1: 150, 2: 35])
        }
    }

    @Test("Monthly average messages covers only the current month")
    func monthlyAverageMessages() throws {
        try provider.withFixture { fixture in
            try fixture.writeStatsCache(StatsCacheJSON().content)
            let stats = try #require(StatsCacheReaderFactory().makeReader().read(claudeDirectory: fixture.root.path))

            #expect(stats.monthlyAvgMessages(calendar: calendar, now: march15) == 15.0)
        }
    }
}
