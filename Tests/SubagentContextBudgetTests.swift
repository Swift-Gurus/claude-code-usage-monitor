@testable import ClaudeUsageBarLib
import Testing

/// AppSettings persistence tests for subagentContextBudget are in AppSettingsTests.swift
/// (requires .serialized suite to avoid UserDefaults race conditions)
@Suite("Subagent context budget")
struct SubagentContextBudgetTests {
    @Test("Token counts")
    func budgetTokens() {
        #expect(SubagentContextBudget.k200.tokens == 200_000)
        #expect(SubagentContextBudget.m1.tokens == 1_000_000)
    }

    @Test("Labels")
    func budgetLabels() {
        #expect(SubagentContextBudget.k200.label == "200K")
        #expect(SubagentContextBudget.m1.label == "1M")
    }
}
