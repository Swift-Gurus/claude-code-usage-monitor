@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: EmptyStatsSessionFileResolverStub
 solid-category: test-double
 solid-stack: [structured-concurrency]
 solid-description: Supplies an empty session-file set to stats page tests.
 */
struct EmptyStatsSessionFileResolverStub: StatsSessionFileResolving {
    func resolveFiles(accounts _: [Account], monthStart _: Date) -> Set<StatsSessionFile> {
        []
    }
}
