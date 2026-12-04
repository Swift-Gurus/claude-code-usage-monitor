@testable import ClaudeUsageBarLib

/**
 solid-name: CodexScenarioRunnerFactory
 solid-category: test-fixture
 solid-description: Creates Codex scenario runners wired with temporary fixtures and the real Codex log parser.
 */
struct CodexScenarioRunnerFactory {
    func makeMessagesRunner() -> CodexMessagesScenarioRunning {
        CodexMessagesScenarioRunner(
            fixtureProvider: TemporaryJSONLFixtureProvider(),
            parser: CodexLogParserFactory().makeParser(includeTokenUsageMessages: true)
        )
    }

    func makeStatsRunner() -> CodexStatsScenarioRunning {
        CodexStatsScenarioRunner(
            fixtureProvider: TemporaryJSONLFixtureProvider(),
            parser: CodexLogParserFactory().makeParser(includeTokenUsageMessages: true)
        )
    }
}
