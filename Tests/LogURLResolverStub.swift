@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: LogURLResolverStub
 solid-category: test-double
 solid-description: Resolves every agent and target to one fixed log file location.
 */
struct LogURLResolverStub: LogURLResolving {
    let url: URL

    func resolveURL(agent _: AgentInfo, target _: LogTarget) -> URL {
        url
    }

    func mostRecentJSONL(in _: URL) -> URL? {
        nil
    }
}
