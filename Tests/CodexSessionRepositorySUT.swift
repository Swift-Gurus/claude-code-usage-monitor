@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CodexSessionRepositorySUT
 solid-category: test-fixture
 solid-description: Prepares the production Codex session repository over a temporary home with threads and rollouts.
 */
struct CodexSessionRepositorySUT {
    let fixture: CodexHomeFixture
    let sql = CodexStateSQL()
    let lines = CodexRolloutLines()
    let epoch = Date(timeIntervalSince1970: 1_735_689_600)
    let parentID = "aaaaaaaa-0000-0000-0000-000000000001"
    let childID = "aaaaaaaa-0000-0000-0000-000000000002"
    let staleID = "aaaaaaaa-0000-0000-0000-000000000003"
    let rolloutOnlyID = "aaaaaaaa-0000-0000-0000-000000000004"

    var now: Date {
        epoch.addingTimeInterval(600)
    }

    var rolloutLines: [String] {
        [
            lines.sessionMeta(at: "2025-01-01T00:08:20Z", cwd: "/rollout", title: nil, startedAt: "2025-01-01T00:08:00Z"),
            lines.turnContext(at: "2025-01-01T00:08:20Z", model: "gpt-rollout", cwd: "/rollout"),
            lines.tokenCount(at: "2025-01-01T00:08:20Z", total: 5_000, last: 900, window: 100_000, rateLimits: nil)
        ]
    }

    func prepareThreads() throws {
        let nowSeconds = Int(now.timeIntervalSince1970)
        try fixture.createStateDatabase(statements: sql.schema + [
            sql.thread(CodexThreadSeed(id: parentID, cwd: "/parent", updatedAt: nowSeconds - 60, title: "Parent", tokens: 20)),
            sql.thread(CodexThreadSeed(id: childID, cwd: "/child", updatedAt: nowSeconds - 30)),
            sql.thread(CodexThreadSeed(id: staleID, cwd: "/stale", updatedAt: nowSeconds - 5_000)),
            sql.edge(parent: parentID, child: childID)
        ])
    }

    func makeRepository() -> CodexSessionInspecting {
        CodexSessionRepositoryFactory().makeRepository(paths: fixture.paths)
    }
}
