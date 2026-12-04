@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("UsageData sources and projects")
struct UsageDataSourceTests {
    private let provider = UsageDataSUTProvider()

    @Test("Multiple PIDs aggregate independently")
    func multiplePIDs() throws {
        try provider.withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "1111", cost: 20, linesAdded: 50, linesRemoved: 10), on: today)
            try sut.fixture.write(DatRecord(pid: "2222", cost: 30, linesAdded: 80, linesRemoved: 20, model: "Sonnet 4.6"), on: today)

            let data = sut.makeUsageData()

            #expect(data.day.cost == 50.0)
            #expect(data.day.linesAdded == 130)
            #expect(data.day.linesRemoved == 30)
            #expect(data.day.cli.byModel["Opus 4.6"]?.cost == 20.0)
            #expect(data.day.cli.byModel["Sonnet 4.6"]?.cost == 30.0)
        }
    }

    @Test("Same PID in CLI and Commander tracked independently")
    func samePIDDifferentSources() throws {
        try provider.withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "1234", cost: 20, linesAdded: 50, linesRemoved: 10), on: today)
            try sut.fixture.writeCommander(
                DatRecord(pid: "1234", cost: 30, linesAdded: 80, linesRemoved: 20, model: "Sonnet 4.6"),
                on: today
            )

            let data = sut.makeUsageData(includeCommander: true)

            #expect(abs(data.day.cost - 50.0) < 0.01, "Both CLI and Commander costs should be counted")
            #expect(data.day.linesAdded == 130, "Lines from both sources should aggregate")
            #expect(abs(data.day.cli.total.cost - 20.0) < 0.01, "CLI cost independent")
            #expect(abs(data.day.commander.total.cost - 30.0) < 0.01, "Commander cost independent")
        }
    }

    @Test("Subagent cost is excluded from main model and project stats and reported separately")
    func subagentSplit() throws {
        try provider.withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "1234", cost: 10, linesAdded: 100, linesRemoved: 50), on: today)
            try sut.fixture.writeProject("/Users/me/work/myproj", pid: "1234", on: today)
            try sut.fixture.writeSubagents(["Opus 4.6": SourceModelStats(cost: 7.5, linesAdded: 40, linesRemoved: 10)], pid: "1234", on: today)

            let data = sut.makeUsageData()
            let project = try #require(data.day.cli.byProject["myproj"])

            #expect(abs(data.day.cost - 10.0) < 0.01)
            #expect(abs((data.day.cli.byModel["Opus 4.6"]?.cost ?? 0) - 2.5) < 0.01)
            #expect(data.day.cli.byModel["Opus 4.6"]?.linesAdded == 60)
            #expect(abs((data.day.cli.subagentsByModel["Opus 4.6"]?.cost ?? 0) - 7.5) < 0.01)
            #expect(abs(project.main.cost - 2.5) < 0.01)
            #expect(project.main.linesAdded == 60)
            #expect(project.main.linesRemoved == 40)
            #expect(abs(project.subagents.cost - 7.5) < 0.01)
            #expect(project.subagents.linesAdded == 40)
        }
    }

    @Test("Entries without a project file are not aggregated by project")
    func unknownProjectSkipped() throws {
        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "1234", cost: 10), on: sut.fixture.today)

            let data = sut.makeUsageData()

            #expect(data.day.cli.byProject.isEmpty)
        }
    }
}
