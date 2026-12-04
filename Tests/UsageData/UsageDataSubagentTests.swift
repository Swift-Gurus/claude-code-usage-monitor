@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("UsageData subagents")
struct UsageDataSubagentTests {
    private let subagentStats = [
        "Opus 4.6": SourceModelStats(cost: 7.5, linesAdded: 0, linesRemoved: 0),
        "Sonnet 4.6": SourceModelStats(cost: 2.5, linesAdded: 0, linesRemoved: 0)
    ]

    @Test("Reads .subagents.json and populates subagentsByModel")
    func readsSubagentsFile() throws {
        try UsageDataSUTProvider().withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "1234", cost: 10.0, linesAdded: 100, linesRemoved: 50), on: today)
            try sut.fixture.writeSubagents(subagentStats, pid: "1234", on: today)

            let subs = sut.makeUsageData().day.cli.subagentsByModel

            #expect(abs((subs["Opus 4.6"]?.cost ?? 0) - 7.5) < 0.001)
            #expect(abs((subs["Sonnet 4.6"]?.cost ?? 0) - 2.5) < 0.001)
        }
    }
}
