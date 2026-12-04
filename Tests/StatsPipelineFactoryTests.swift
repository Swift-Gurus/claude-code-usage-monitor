@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: StatsPipelineFactoryTests
 solid-category: unit-test
 solid-stack: [structured-concurrency]
 solid-description: Verifies the stats pipeline factory assembles working aggregation and session resolution collaborators.
 */
@Suite("Stats Pipeline Factory")
struct StatsPipelineFactoryTests {
    private let factory = StatsPipelineFactory()
    private let directoryProvider: TemporaryDirectoryProviding = IsolatedTemporaryDirectoryProvider()
    private let claudeTranscript = """
    {"type":"assistant","timestamp":"2026-08-04T09:00:00.000Z","message":{"id":"msg_1","model":"claude-opus-4-6","usage":{"input_tokens":10,\
    "output_tokens":5},"content":[{"type":"tool_use","id":"tool_1","name":"Bash","input":{"command":"echo hi"}}]}}
    """

    @Test("Aggregator built by the factory counts Claude tool calls")
    func aggregatorCountsClaudeToolCalls() async throws {
        let stats = try await directoryProvider.withDirectory { directory in
            let url = directory.appendingPathComponent("claude.jsonl")
            try Data(claudeTranscript.utf8).write(to: url)

            return await factory.makeFileAggregator().aggregate(files: [StatsSessionFile(url: url, format: .claude)])["2026-08-04"]
        }

        #expect(try #require(stats).tools.countsByName["Bash"] == 1)
    }

    @Test("Session resolver built by the factory resolves the parent transcript")
    func sessionResolverResolvesParentTranscript() {
        let projectsDir = URL(fileURLWithPath: "/tmp/stats-pipeline-factory-projects")

        let files = factory.makeSessionResolver().resolveSessionFiles(
            sessionID: "session-1",
            workingDir: "/tmp/work",
            projectsDir: projectsDir
        )

        #expect(files.contains { $0.lastPathComponent == "session-1.jsonl" })
    }
}
