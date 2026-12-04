@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("UsageData PID deduplication")
struct UsagePIDDeduplicationTests {
    private let provider = UsageDataSUTProvider()

    @Test("Two PIDs with identical content on the same day count once")
    func exactDuplicateCountedOnce() throws {
        try provider.withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "1111", cost: 20, linesAdded: 50, linesRemoved: 10), on: today)
            try sut.fixture.write(DatRecord(pid: "2222", cost: 20, linesAdded: 50, linesRemoved: 10), on: today)

            let data = sut.makeUsageData()

            #expect(abs(data.day.cost - 20.0) < 0.01)
            #expect(data.day.linesAdded == 50)
        }
    }

    @Test("Exact duplicates keep the PID that has a prior-day entry for incremental cost")
    func exactDuplicateKeepsPIDWithPriorDay() throws {
        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "1111", cost: 5), on: sut.fixture.daysAgo(1))
            try sut.fixture.write(DatRecord(pid: "1111", cost: 20), on: sut.fixture.today)
            try sut.fixture.write(DatRecord(pid: "2222", cost: 20), on: sut.fixture.today)

            let data = sut.makeUsageData()

            #expect(abs(data.day.cost - 15.0) < 0.01)
        }
    }

    @Test("PIDs sharing a session ID merge to the highest cumulative cost")
    func sharedSessionMergesToHighestCost() throws {
        try provider.withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "1111", cost: 20, linesAdded: 50), on: today)
            try sut.fixture.write(DatRecord(pid: "2222", cost: 35, linesAdded: 70), on: today)
            try sut.fixture.writeSession("session-a", pid: "1111", on: today)
            try sut.fixture.writeSession("session-a", pid: "2222", on: today)

            let data = sut.makeUsageData()

            #expect(abs(data.day.cost - 35.0) < 0.01)
            #expect(data.day.linesAdded == 70)
        }
    }

    @Test("Session restarted under a new PID subtracts the earliest baseline of the old PID")
    func sharedSessionKeepsEarliestBaseline() throws {
        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "1111", cost: 40), on: sut.fixture.daysAgo(1))
            try sut.fixture.write(DatRecord(pid: "1111", cost: 55), on: sut.fixture.today)
            try sut.fixture.write(DatRecord(pid: "2222", cost: 60), on: sut.fixture.today)
            try sut.fixture.writeSession("session-a", pid: "1111", on: sut.fixture.daysAgo(1))
            try sut.fixture.writeSession("session-a", pid: "2222", on: sut.fixture.today)

            let data = sut.makeUsageData()

            #expect(abs(data.day.cost - 20.0) < 0.01)
        }
    }

    @Test("Merged PID keeps the loser's model history when the winner has none")
    func sharedSessionKeepsModelHistory() throws {
        try provider.withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "1111", cost: 20), on: today)
            try sut.fixture.write(DatRecord(pid: "2222", cost: 30, model: "Sonnet 4.6"), on: today)
            try sut.fixture.writeModels(
                pid: "1111",
                on: today,
                lines: [
                    ModelSwitchLine(cost: 0, model: "Opus 4.6"),
                    ModelSwitchLine(cost: 10, model: "Sonnet 4.6")
                ]
            )
            try sut.fixture.writeSession("session-a", pid: "1111", on: today)
            try sut.fixture.writeSession("session-a", pid: "2222", on: today)

            let data = sut.makeUsageData()

            #expect(abs(data.day.cost - 30.0) < 0.01)
            #expect(data.day.cli.byModel["Opus 4.6"] != nil)
        }
    }
}
