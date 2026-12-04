@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CodexRolloutStoreSUT
 solid-category: test-fixture
 solid-description: Prepares the production rollout store over a temporary Codex home with ready-made rollout lines.
 */
struct CodexRolloutStoreSUT {
    let fixture: CodexHomeFixture
    let lines = CodexRolloutLines()
    let threadID = "11111111-1111-1111-1111-111111111111"
    let otherThreadID = "22222222-2222-2222-2222-222222222222"
    let epoch = Date(timeIntervalSince1970: 1_735_689_600)

    var fullRollout: [String] {
        [
            lines.sessionMeta(at: "2025-01-01T00:00:01.000Z", cwd: "/work", title: "Rollout title", startedAt: "2025-01-01T00:00:00.500Z"),
            lines.turnContext(at: "2025-01-01T00:00:02.000Z", model: "gpt-5", cwd: "/work/sub"),
            lines.tokenCount(
                at: "2025-01-01T00:00:03.000Z",
                total: 1_500,
                last: 400,
                window: 200_000,
                rateLimits: lines.rateLimits(primary: 12.5, secondary: 40)
            ),
            lines.line(at: "2025-01-01T00:00:09Z", type: "response_item", payload: #"{"type":"message"}"#)
        ]
    }

    func makeStore() -> CodexRolloutReading {
        CodexSessionRepositoryFactory().makeRolloutStore(paths: fixture.paths)
    }
}
