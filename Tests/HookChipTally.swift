@testable import ClaudeUsageBarLib

/**
 solid-name: HookChipTally
 solid-category: test-fixture
 solid-description: Counts the started and completed hook chips attached to one log message.
 */
struct HookChipTally {
    let starts: Int
    let completes: Int

    var isPaired: Bool {
        starts > 0 && completes > 0
    }

    init(message: LogMessage) {
        let hooks = message.toolCalls.compactMap(\.data.hookData)
        starts = hooks.filter { $0.status == .progress }.count
        completes = hooks.filter { ($0.status == .success || $0.status == .blockingError) && $0.durationMs != nil }.count
    }
}
