@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("UsageData period rollups")
struct UsageDataPeriodTests {
    private let provider = UsageDataSUTProvider()

    @Test("Multi-day session within same month uses full cumulative for month")
    func multiDayIncrementalSameMonth() throws {
        let dayOfMonth = Calendar.current.component(.day, from: Date())
        try #require(dayOfMonth > 1, "Skipped: today is the 1st, yesterday is in a different month")

        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "1234", cost: 40, linesAdded: 100, linesRemoved: 50), on: sut.fixture.daysAgo(1))
            try sut.fixture.write(DatRecord(pid: "1234", cost: 55, linesAdded: 150, linesRemoved: 70), on: sut.fixture.today)

            let data = sut.makeUsageData()

            #expect(abs(data.day.cost - 15.0) < 0.01)
            #expect(data.day.linesAdded == 50)
            #expect(data.day.linesRemoved == 20)
            #expect(abs(data.month.cost - 55.0) < 0.01)
        }
    }

    @Test("Prior-month entry excluded from current month cost")
    func priorMonthExcluded() throws {
        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "old-session", cost: 100, linesAdded: 500, linesRemoved: 200), on: sut.fixture.lastOfPreviousMonth)
            try sut.fixture.write(DatRecord(pid: "new-session", cost: 25, linesAdded: 50, linesRemoved: 10), on: sut.fixture.today)

            let data = sut.makeUsageData()

            #expect(abs(data.day.cost - 25.0) < 0.01)
            #expect(abs(data.month.cost - 25.0) < 0.01)
        }
    }

    @Test("Session spanning the month boundary subtracts the pre-month baseline from month and day")
    func monthBoundaryBaseline() throws {
        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "1234", cost: 40, linesAdded: 100, linesRemoved: 50), on: sut.fixture.lastOfPreviousMonth)
            try sut.fixture.write(DatRecord(pid: "1234", cost: 55, linesAdded: 150, linesRemoved: 70), on: sut.fixture.today)

            let data = sut.makeUsageData()

            #expect(abs(data.month.cost - 15.0) < 0.01)
            #expect(data.month.linesAdded == 50)
            #expect(abs(data.day.cost - 15.0) < 0.01)
        }
    }

    @Test("Single-day session, today equals cumulative")
    func singleDayNoDedup() throws {
        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "5555", cost: 25, linesAdded: 30, linesRemoved: 10, model: "Haiku 4.5"), on: sut.fixture.today)

            let data = sut.makeUsageData()

            #expect(abs(data.day.cost - 25.0) < 0.01)
            #expect(abs(data.month.cost - 25.0) < 0.01)
        }
    }

    @Test("Week aggregation excludes entries from before this week")
    func weekBoundary() throws {
        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "old", cost: 100, linesAdded: 500, linesRemoved: 200), on: sut.fixture.daysAgo(14))
            try sut.fixture.write(DatRecord(pid: "new", cost: 10, linesAdded: 20, linesRemoved: 5, model: "Sonnet 4.6"), on: sut.fixture.today)

            let data = sut.makeUsageData()

            #expect(abs(data.week.cost - 10.0) < 0.01)
            #expect(data.month.cost >= 10.0)
        }
    }

    @Test("Daily costs are recorded per account by day of month")
    func dailyCostsByAccount() throws {
        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "1234", cost: 12), on: sut.fixture.today)

            let data = sut.makeUsageData()
            let stats = try #require(data.byAccount[data.accounts[0].id])
            let dayOfMonth = Calendar.current.component(.day, from: Date())

            #expect(abs((stats.dailyCosts[dayOfMonth] ?? 0) - 12.0) < 0.01)
            #expect(abs(stats.day.cost - 12.0) < 0.01)
            #expect(abs(stats.week.cost - 12.0) < 0.01)
            #expect(abs(stats.month.cost - 12.0) < 0.01)
        }
    }

    @Test("Empty directory produces zero stats")
    func emptyDir() throws {
        try provider.withSUT { sut in
            let data = sut.makeUsageData()

            #expect(data.day.cost == 0)
            #expect(data.week.cost == 0)
            #expect(data.month.cost == 0)
        }
    }

    @Test("Missing .dat files ignored gracefully")
    func missingDat() throws {
        try provider.withSUT { sut in
            try sut.fixture.writeModels(
                pid: "9999",
                on: sut.fixture.today,
                lines: [
                    ModelSwitchLine(cost: 0, model: "Opus 4.6"),
                    ModelSwitchLine(cost: 10, linesAdded: 5, linesRemoved: 2, model: "Sonnet 4.6")
                ]
            )

            let data = sut.makeUsageData()

            #expect(data.day.cost == 0)
        }
    }
}
