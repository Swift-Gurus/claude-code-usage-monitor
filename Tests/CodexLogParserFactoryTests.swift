@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: CodexLogParserFactoryTests
 solid-category: unit-test
 solid-description: Verifies the Codex log parser factory assembles a parser that honours token usage configuration.
 */
@Suite("Codex Log Parser Factory")
struct CodexLogParserFactoryTests {
    private let factory = CodexLogParserFactory()
    private let fixtureProvider = TemporaryJSONLFixtureProvider()
    private let tokenUsageRollout = """
    {"timestamp":"2026-08-04T10:00:00.000Z","type":"event_msg","payload":{"type":"token_count","info":{"total_token_usage":{"input_tokens":100,\
    "cached_input_tokens":40,"cache_write_input_tokens":10,"output_tokens":20,"total_tokens":120}}}}
    """

    @Test("Parser including token usage counts tokens")
    func parserIncludingTokenUsageCountsTokens() throws {
        let runner = makeRunner(includeTokenUsageMessages: true)

        let stats = try runner.aggregate(tokenUsageRollout)

        #expect(stats.tokens.outputTokens == 20)
    }

    @Test("Parser excluding token usage ignores tokens")
    func parserExcludingTokenUsageIgnoresTokens() throws {
        let runner = makeRunner(includeTokenUsageMessages: false)

        let stats = try runner.aggregate(tokenUsageRollout)

        #expect(stats.tokens.outputTokens == 0)
    }

    private func makeRunner(includeTokenUsageMessages: Bool) -> CodexStatsScenarioRunning {
        CodexStatsScenarioRunner(
            fixtureProvider: fixtureProvider,
            parser: factory.makeParser(includeTokenUsageMessages: includeTokenUsageMessages)
        )
    }
}
