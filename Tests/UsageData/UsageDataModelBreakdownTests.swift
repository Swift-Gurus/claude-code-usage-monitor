@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("UsageData model breakdown")
struct UsageDataModelBreakdownTests {
    private let provider = UsageDataSUTProvider()

    @Test("Single model, all cost attributed to one model")
    func singleModel() throws {
        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "1234", cost: 50, linesAdded: 100, linesRemoved: 50), on: sut.fixture.today)

            let data = sut.makeUsageData()

            #expect(data.day.cost == 50.0)
            #expect(data.day.cli.byModel["Opus 4.6"] == SourceModelStats(cost: 50.0, linesAdded: 100, linesRemoved: 50))
            #expect(data.day.cli.byModel.count == 1)
        }
    }

    @Test("Multi-model transitions split cost correctly")
    func multiModelBreakdown() throws {
        try provider.withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "1234", cost: 55, linesAdded: 200, linesRemoved: 100), on: today)
            try sut.fixture.writeModels(
                pid: "1234",
                on: today,
                lines: [
                    ModelSwitchLine(cost: 0, model: "Opus 4.6"),
                    ModelSwitchLine(cost: 45, linesAdded: 150, linesRemoved: 70, model: "Sonnet 4.6"),
                    ModelSwitchLine(cost: 50, linesAdded: 180, linesRemoved: 90, model: "Opus 4.6")
                ]
            )

            let data = sut.makeUsageData()

            #expect(data.day.cost == 55.0)
            #expect(abs((data.day.cli.byModel["Opus 4.6"]?.cost ?? 0) - 50.0) < 0.01)
            #expect(abs((data.day.cli.byModel["Sonnet 4.6"]?.cost ?? 0) - 5.0) < 0.01)
        }
    }

    @Test("Model breakdown with two models equal split")
    func equalSplit() throws {
        try provider.withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "5678", cost: 100, model: "Sonnet 4.6"), on: today)
            try sut.fixture.writeModels(
                pid: "5678",
                on: today,
                lines: [
                    ModelSwitchLine(cost: 0, model: "Opus 4.6"),
                    ModelSwitchLine(cost: 50, model: "Sonnet 4.6")
                ]
            )

            let data = sut.makeUsageData()

            #expect(abs((data.day.cli.byModel["Opus 4.6"]?.cost ?? 0) - 50.0) < 0.01)
            #expect(abs((data.day.cli.byModel["Sonnet 4.6"]?.cost ?? 0) - 50.0) < 0.01)
        }
    }

    @Test("Single entry in .models, no breakdown, falls back to .dat model")
    func singleModelEntry() throws {
        try provider.withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "9999", cost: 30, linesAdded: 10, linesRemoved: 5, model: "Haiku 4.5"), on: today)
            try sut.fixture.writeModels(pid: "9999", on: today, lines: [ModelSwitchLine(cost: 0, model: "Haiku 4.5")])

            let data = sut.makeUsageData()

            #expect(data.day.cli.byModel["Haiku 4.5"]?.cost == 30.0)
            #expect(data.day.cli.byModel.count == 1)
        }
    }

    @Test("Multi-day session with model switch today splits incremental cost correctly")
    func multiDayModelSwitch() throws {
        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "1234", cost: 40, linesAdded: 100, linesRemoved: 50), on: sut.fixture.daysAgo(1))
            try sut.fixture.write(
                DatRecord(pid: "1234", cost: 60, linesAdded: 200, linesRemoved: 80, model: "Sonnet 4.6"),
                on: sut.fixture.today
            )
            try sut.fixture.writeModels(
                pid: "1234",
                on: sut.fixture.today,
                lines: [
                    ModelSwitchLine(cost: 40, linesAdded: 100, linesRemoved: 50, model: "Opus 4.6"),
                    ModelSwitchLine(cost: 50, linesAdded: 160, linesRemoved: 70, model: "Sonnet 4.6")
                ]
            )

            let data = sut.makeUsageData()

            #expect(abs(data.day.cost - 20.0) < 0.01)
            #expect(abs((data.day.cli.byModel["Opus 4.6"]?.cost ?? 0) - 10.0) < 0.01)
            #expect(abs((data.day.cli.byModel["Sonnet 4.6"]?.cost ?? 0) - 10.0) < 0.01)
        }
    }

    @Test("Midnight-spanning session scales model costs proportionally to the incremental cost")
    func midnightSpanningScalesModelCosts() throws {
        try provider.withSUT { sut in
            try sut.fixture.write(DatRecord(pid: "1234", cost: 40), on: sut.fixture.daysAgo(1))
            try sut.fixture.write(DatRecord(pid: "1234", cost: 60, model: "Sonnet 4.6"), on: sut.fixture.today)
            try sut.fixture.writeModels(
                pid: "1234",
                on: sut.fixture.today,
                lines: [
                    ModelSwitchLine(cost: 0, model: "Opus 4.6"),
                    ModelSwitchLine(cost: 30, model: "Sonnet 4.6")
                ]
            )

            let data = sut.makeUsageData()

            #expect(abs(data.day.cost - 20.0) < 0.01)
            #expect(abs((data.day.cli.byModel["Opus 4.6"]?.cost ?? 0) - 10.0) < 0.01)
            #expect(abs((data.day.cli.byModel["Sonnet 4.6"]?.cost ?? 0) - 10.0) < 0.01)
        }
    }

    @Test(".models started mid-session, untracked initial cost attributed to first model")
    func modelsStartedMidSession() throws {
        try provider.withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "53590", cost: 46.12, linesAdded: 1_605, linesRemoved: 421, model: "Sonnet 4.6"), on: today)
            try sut.fixture.writeModels(
                pid: "53590",
                on: today,
                lines: [
                    ModelSwitchLine(cost: 39.87, linesAdded: 1_603, linesRemoved: 419, model: "Opus 4.6"),
                    ModelSwitchLine(cost: 39.87, linesAdded: 1_603, linesRemoved: 419, model: "Sonnet 4.6"),
                    ModelSwitchLine(cost: 43.12, linesAdded: 1_603, linesRemoved: 419, model: "Sonnet 4.6"),
                    ModelSwitchLine(cost: 46.12, linesAdded: 1_605, linesRemoved: 421, model: "Sonnet 4.6")
                ]
            )

            let data = sut.makeUsageData()
            let opus = data.day.cli.byModel["Opus 4.6"]?.cost ?? 0
            let sonnet = data.day.cli.byModel["Sonnet 4.6"]?.cost ?? 0

            #expect(abs(opus - 39.87) < 0.01, "Opus should get pre-tracking cost")
            #expect(abs(sonnet - 6.25) < 0.01, "Sonnet should get only tracked cost")
            #expect(abs(opus + sonnet - 46.12) < 0.01, "Total should equal .dat cost")
        }
    }

    @Test("Three model switches in one session, each model segment attributed proportional cost")
    func threeModelSwitches() throws {
        try provider.withSUT { sut in
            let today = sut.fixture.today
            try sut.fixture.write(DatRecord(pid: "7777", cost: 100), on: today)
            try sut.fixture.writeModels(
                pid: "7777",
                on: today,
                lines: [
                    ModelSwitchLine(cost: 0, model: "Opus 4.6"),
                    ModelSwitchLine(cost: 30, model: "Sonnet 4.6"),
                    ModelSwitchLine(cost: 50, model: "Haiku 4.5"),
                    ModelSwitchLine(cost: 60, model: "Opus 4.6")
                ]
            )

            let data = sut.makeUsageData()
            let opus = data.day.cli.byModel["Opus 4.6"]?.cost ?? 0
            let sonnet = data.day.cli.byModel["Sonnet 4.6"]?.cost ?? 0
            let haiku = data.day.cli.byModel["Haiku 4.5"]?.cost ?? 0

            #expect(abs(opus - 70.0) < 0.01)
            #expect(abs(sonnet - 20.0) < 0.01)
            #expect(abs(haiku - 10.0) < 0.01)
            #expect(abs(opus + sonnet + haiku - 100.0) < 0.01)
        }
    }
}
