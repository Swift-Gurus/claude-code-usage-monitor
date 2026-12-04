@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: StatsPipelineDiagnosticTests
 solid-category: unit-test
 solid-description: Diagnostic tests verifying that stats pipeline collects real session data, resolves files correctly, and produces valid monthly
    aggregations.
 */
@Suite("StatsPipelineDiagnostic")
struct StatsPipelineDiagnosticTests {
    private var account: Account {
        Account(name: "Default", claudeDir: NSHomeDirectory() + "/.claude")
    }

    private var boundaries: PeriodBoundaries {
        PeriodBoundaries(now: Date(), calendar: .current)
    }

    private var resolvedFiles: Set<StatsSessionFile> {
        get async {
            await StatsPipelineFactory().makeFileResolver().resolveFiles(accounts: [account], monthStart: boundaries.monthStart)
        }
    }

    @Test("working dirs are collected from real usage data")
    func collectsWorkingDirs() {
        let workingDirs = SessionWorkingDirCollector(fileSystem: FileManager.default).collect(under: account.usageDir, since: boundaries.monthStart)
        print("workingDirs:", workingDirs)
        #expect(!workingDirs.isEmpty)
    }

    @Test("session files resolve to existing paths")
    func resolvesFiles() async {
        let files = await resolvedFiles
        print("resolved:", files.map(\.url.path))
        let existing = files.filter { FileManager.default.fileExists(atPath: $0.url.path) }
        print("existing:", existing.map(\.url.path))
        #expect(!existing.isEmpty)
    }

    @Test("aggregation and rollup produce non-zero month totals")
    func rollsUpNonZero() async {
        let files = await resolvedFiles
        let statsByDay = await StatsPipelineFactory().makeFileAggregator().aggregate(files: files)
        print("statsByDay:", statsByDay.mapValues { $0.tools.total })
        let rollup = DefaultStatsRollupProvider().rollup(statsByDay: statsByDay, boundaries: boundaries)
        print("month tools:", rollup.month.tools.total)
        #expect(rollup.month.tools.total > 0)
    }
}
